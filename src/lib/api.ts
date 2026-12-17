import supabase from './supabase';

export class ApiError extends Error {
  status: number;
  code?: string;
  constructor(message: string, status: number, code?: string) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export const SESSION_EXPIRED_EVENT = 'doorproof:session-expired';

// Single-flight mutex so concurrent requests never trigger competing Supabase refresh-token rotations
let inflightRefresh: Promise<string | null> | null = null;
let handlingExpiry = false;

async function refreshAccessTokenOnce(): Promise<string | null> {
  if (!inflightRefresh) {
    inflightRefresh = supabase.auth
      .refreshSession()
      .then(({ data, error }) => {
        if (error || !data.session?.access_token) return null;
        return data.session.access_token;
      })
      .catch(() => null)
      .finally(() => {
        inflightRefresh = null;
      });
  }
  return inflightRefresh;
}

async function getValidAccessToken(forceRefresh = false): Promise<string | null> {
  if (forceRefresh) {
    return refreshAccessTokenOnce();
  }
  const { data } = await supabase.auth.getSession();
  const session = data.session;
  if (!session?.access_token) return null;

  // Proactively refresh if token expires within 60 seconds
  const nowSec = Math.floor(Date.now() / 1000);
  if (session.expires_at && session.expires_at - nowSec < 60) {
    const refreshed = await refreshAccessTokenOnce();
    if (refreshed) return refreshed;
  }
  return session.access_token;
}

async function triggerCleanSignOut() {
  if (handlingExpiry) return;
  handlingExpiry = true;
  try {
    await supabase.auth.signOut({ scope: 'local' });
  } catch {
    // ignore signOut errors
  } finally {
    window.dispatchEvent(new CustomEvent(SESSION_EXPIRED_EVENT));
    if (window.location.pathname !== '/login') {
      window.location.replace('/login?expired=1');
    }
    setTimeout(() => {
      handlingExpiry = false;
    }, 2000);
  }
}

export async function apiFetch<T = any>(
  path: string,
  options: RequestInit & { orgId?: string } = {}
): Promise<T> {
  const execute = async (token: string | null) => {
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      ...(options.headers as Record<string, string>),
    };
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }
    if (options.orgId) {
      headers['X-Organization-Id'] = options.orgId;
    }
    return fetch(path, { ...options, headers });
  };

  let token = await getValidAccessToken(false);
  let res = await execute(token);

  // On 401, attempt ONE mutex-guarded refresh + retry before cleanly signing out
  if (res.status === 401) {
    const refreshedToken = await getValidAccessToken(true);
    if (refreshedToken && refreshedToken !== token) {
      token = refreshedToken;
      res = await execute(token);
    }
  }

  const text = await res.text();
  let json: any = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { error: text || 'Unexpected server response' };
  }

  if (res.status === 401) {
    await triggerCleanSignOut();
    throw new ApiError(
      'Your session expired. Redirecting to sign in...',
      401,
      json?.code || 'SESSION_EXPIRED'
    );
  }

  if (!res.ok) {
    throw new ApiError(json?.error || `Request failed (${res.status})`, res.status, json?.code);
  }
  return json as T;
}

export function fileToBase64(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const result = String(reader.result || '');
      const base64 = result.includes(',') ? result.split(',')[1] : result;
      resolve(base64);
    };
    reader.onerror = () => reject(new Error('Failed to read file'));
    reader.readAsDataURL(file);
  });
}
