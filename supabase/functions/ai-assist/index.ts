// DoorProof AI — Supabase Edge Function for Human-in-the-Loop AI Assistance
// Supports OpenAI (OPENAI_API_KEY), Anthropic (ANTHROPIC_API_KEY), or Google Gemini (GEMINI_API_KEY).
// Deploy via:
//   supabase secrets set OPENAI_API_KEY=...  (or ANTHROPIC_API_KEY=... or GEMINI_API_KEY=...)
//   supabase functions deploy ai-assist
// NEVER independently certifies legal or fire-code compliance.

/* eslint-disable @typescript-eslint/ban-ts-comment */
// @ts-nocheck
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const SYSTEM_PROMPT =
  'You are DoorProof AI Assistant for UK and US fire-door contractors. Draft concise operational suggestions ONLY (inspection summaries, deficiency wording, remediation notes, evidence tags). Never certify legal or BS 8214/NFPA compliance. Always state that qualified human professional review is mandatory.';

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });

  const openAiKey = Deno.env.get('OPENAI_API_KEY');
  const anthropicKey = Deno.env.get('ANTHROPIC_API_KEY');
  const geminiKey = Deno.env.get('GEMINI_API_KEY');

  if (!openAiKey && !anthropicKey && !geminiKey) {
    return new Response(
      JSON.stringify({
        configured: false,
        error:
          'AI provider credentials (OPENAI_API_KEY, ANTHROPIC_API_KEY, or GEMINI_API_KEY) are not configured in Supabase Edge Function secrets. No synthetic AI output was generated.',
      }),
      { status: 503, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }

  const authHeader = req.headers.get('Authorization');
  if (!authHeader) {
    return new Response(JSON.stringify({ error: 'Unauthorized' }), {
      status: 401,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_ANON_KEY') ?? '',
    { global: { headers: { Authorization: authHeader } } }
  );

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) {
    return new Response(JSON.stringify({ error: 'Invalid or expired user token' }), {
      status: 401,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  const { mode, inputText } = await req.json();
  const prompt = `Mode: ${mode}\n\n${inputText}`;

  if (openAiKey) {
    const resp = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: { Authorization: `Bearer ${openAiKey}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        model: 'gpt-4o-mini',
        messages: [
          { role: 'system', content: SYSTEM_PROMPT },
          { role: 'user', content: prompt },
        ],
      }),
    });
    const json = await resp.json();
    return new Response(
      JSON.stringify({
        configured: true,
        provider: 'openai',
        requiresHumanReview: true,
        suggestion: json.choices?.[0]?.message?.content || '',
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }

  if (anthropicKey) {
    const resp = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: {
        'x-api-key': anthropicKey,
        'anthropic-version': '2023-06-01',
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: 'claude-3-5-haiku-latest',
        max_tokens: 700,
        system: SYSTEM_PROMPT,
        messages: [{ role: 'user', content: prompt }],
      }),
    });
    const json = await resp.json();
    return new Response(
      JSON.stringify({
        configured: true,
        provider: 'anthropic',
        requiresHumanReview: true,
        suggestion: json.content?.[0]?.text || '',
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }

  if (geminiKey) {
    const resp = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${geminiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
          contents: [{ role: 'user', parts: [{ text: prompt }] }],
        }),
      }
    );
    const json = await resp.json();
    const text = json.candidates?.[0]?.content?.parts?.[0]?.text || '';
    return new Response(
      JSON.stringify({
        configured: true,
        provider: 'gemini',
        requiresHumanReview: true,
        suggestion: text,
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }

  return new Response(JSON.stringify({ configured: false, error: 'Unsupported provider configuration' }), {
    status: 503,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
});
