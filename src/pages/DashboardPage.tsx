import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  Briefcase,
  Building2,
  DoorClosed,
  ClipboardCheck,
  AlertTriangle,
  Wrench,
  CheckCircle2,
  Clock,
  ArrowUpRight,
  Activity,
  CalendarClock,
  FileText,
  ShieldCheck,
  ChevronRight,
  Layers,
} from 'lucide-react';
import { motion } from 'framer-motion';
import {
  ResponsiveContainer,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid,
  PieChart,
  Pie,
  Cell,
} from 'recharts';
import { apiFetch } from '../lib/api';
import { useAuth } from '../contexts/AuthContext';
import {
  DashboardSkeleton,
  InlineAlert,
  StatusBadge,
} from '../components/UiPrimitives';

const PIE_COLORS = ['#10b981', '#e11d48', '#f59e0b', '#94a3b8'];

const RANGES = [
  { id: '30d', label: '30D' },
  { id: '90d', label: '90D' },
  { id: '6m', label: '6M' },
  { id: 'all', label: 'All' },
];

export default function DashboardPage() {
  const { workspace } = useAuth();
  const [range, setRange] = useState('6m');
  const [data, setData] = useState<any>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    setLoading(true);
    setError(null);
    apiFetch(`/api/dashboard?range=${range}`)
      .then(setData)
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false));
  }, [range]);

  if (loading && !data) return <DashboardSkeleton />;
  if (error) return <InlineAlert type="error" message={error} />;
  if (!data) return null;

  const {
    kpis,
    charts,
    upcomingTasks = [],
    recurringReminders = [],
    recentActivity = [],
  } = data;

  const primaryKpis = [
    {
      label: 'Registered Fire Doors',
      value: kpis.doorsCount,
      sub: `${kpis.passedDoors} passing • ${kpis.failedDoors} flagged`,
      icon: DoorClosed,
      to: '/doors',
      tone: 'text-blue-600 bg-blue-600/10 border-blue-600/20',
      valueTone: 'text-slate-950',
    },
    {
      label: 'Open Deficiencies',
      value: kpis.openDeficiencies,
      sub: kpis.overdueTasks > 0 ? `${kpis.overdueTasks} overdue action items` : 'All within SLA deadlines',
      icon: AlertTriangle,
      to: '/deficiencies',
      tone: 'text-rose-600 bg-rose-500/10 border-rose-500/20',
      valueTone: kpis.openDeficiencies > 0 ? 'text-rose-600' : 'text-emerald-600',
    },
    {
      label: 'Active Remediations',
      value: kpis.pendingRepairs,
      sub: `${kpis.verifiedRepairs} repairs verified in period`,
      icon: Wrench,
      to: '/remediation',
      tone: 'text-amber-700 bg-amber-500/10 border-amber-500/20',
      valueTone: 'text-slate-950',
    },
    {
      label: 'Completed Inspections',
      value: kpis.completedInspections,
      sub: `${kpis.clientsCount} clients • ${kpis.buildingsCount} buildings`,
      icon: ClipboardCheck,
      to: '/inspections',
      tone: 'text-emerald-700 bg-emerald-500/10 border-emerald-500/20',
      valueTone: 'text-emerald-700',
    },
  ];

  const portfolioPills = [
    { label: 'Active Clients', value: kpis.clientsCount, icon: Briefcase, to: '/clients' },
    { label: 'Buildings', value: kpis.buildingsCount, icon: Building2, to: '/buildings' },
    { label: 'Verified Repairs', value: kpis.verifiedRepairs, icon: CheckCircle2, to: '/remediation' },
    { label: 'Published Reports', value: kpis.reportsCount || 0, icon: FileText, to: '/reports' },
  ];

  return (
    <motion.div
      initial={{ opacity: 0, y: 6 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.22 }}
      className="space-y-6"
    >
      {/* Executive Command Hero Banner */}
      <div className="relative overflow-hidden rounded-2xl glass-dark text-white p-6 sm:p-7 shadow-xl">
        <div
          className="pointer-events-none absolute -top-24 right-8 w-80 h-80 rounded-full opacity-30 blur-3xl"
          style={{ background: 'radial-gradient(circle, #2563eb 0%, transparent 70%)' }}
        />
        <div
          className="pointer-events-none absolute -bottom-24 left-1/3 w-72 h-72 rounded-full opacity-20 blur-3xl"
          style={{ background: 'radial-gradient(circle, #0ea5e9 0%, transparent 70%)' }}
        />

        <div className="relative z-10 flex flex-col lg:flex-row lg:items-center justify-between gap-6">
          <div className="space-y-2 max-w-xl">
            <div className="inline-flex items-center gap-2 px-2.5 py-1 rounded-full bg-white/8 border border-white/12 text-[11px] font-medium text-blue-300">
              <ShieldCheck className="w-3.5 h-3.5 text-blue-400" />
              {workspace?.organization?.name || 'DoorProof AI'} • Live Telemetry
            </div>
            <h1 className="text-2xl sm:text-[26px] font-semibold tracking-tight text-white">
              Fire Door Compliance Overview
            </h1>
            <p className="text-xs sm:text-[13px] text-slate-300/90 leading-relaxed">
              Real-time operational health across registered assemblies, active field inspections,
              technician remediation velocity, and client handover packages.
            </p>
          </div>

          <div className="flex flex-col sm:items-end gap-3">
            {/* Segmented Range Filter */}
            <div className="inline-flex items-center gap-1 p-1 rounded-xl bg-white/8 border border-white/12 backdrop-blur-md self-start sm:self-auto">
              {RANGES.map((r) => (
                <button
                  key={r.id}
                  onClick={() => setRange(r.id)}
                  className={`px-3 py-1 text-xs font-medium rounded-lg transition-all ${
                    range === r.id
                      ? 'bg-blue-600 text-white shadow-sm'
                      : 'text-slate-300 hover:text-white hover:bg-white/8'
                  }`}
                >
                  {r.label}
                </button>
              ))}
            </div>

            {/* Primary Quick Actions */}
            <div className="flex flex-wrap items-center gap-2">
              {kpis.overdueTasks > 0 && (
                <Link
                  to="/deficiencies"
                  className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-rose-500/20 border border-rose-400/35 text-xs font-semibold text-rose-200 hover:bg-rose-500/30 transition-colors"
                >
                  <Clock className="w-3.5 h-3.5" />
                  {kpis.overdueTasks} Overdue
                </Link>
              )}
              <Link
                to="/reports"
                className="inline-flex items-center gap-1.5 px-3.5 py-2 text-xs font-medium rounded-xl bg-white/10 hover:bg-white/16 border border-white/15 text-white transition-colors"
              >
                <FileText className="w-3.5 h-3.5" />
                Generate PDF
              </Link>
              <Link
                to="/inspections"
                className="inline-flex items-center gap-1.5 px-4 py-2 text-xs font-semibold rounded-xl bg-blue-600 hover:bg-blue-500 text-white shadow-md shadow-blue-950/40 transition-all"
              >
                New Inspection
                <ArrowUpRight className="w-3.5 h-3.5" />
              </Link>
            </div>
          </div>
        </div>

        {/* Live Compliance & Remediation Gauges inside Hero */}
        <div className="relative z-10 grid grid-cols-1 md:grid-cols-2 gap-4 mt-6 pt-5 border-t border-white/10">
          <div className="bg-white/5 border border-white/10 rounded-xl px-4 py-3.5 backdrop-blur-sm">
            <div className="flex items-center justify-between text-xs">
              <span className="text-slate-300 font-medium">Inspected Assembly Pass Rate</span>
              <span className="font-mono font-semibold text-white text-sm">{kpis.passRate}%</span>
            </div>
            <div className="w-full h-1.5 bg-white/10 rounded-full mt-2.5 overflow-hidden">
              <div
                className="h-full bg-gradient-to-r from-blue-500 to-emerald-400 rounded-full transition-all duration-500"
                style={{ width: `${kpis.passRate}%` }}
              />
            </div>
            <div className="mt-1.5 text-[11px] text-slate-400">
              {kpis.passedDoors} passing doors out of {kpis.passedDoors + kpis.failedDoors} inspected
            </div>
          </div>

          <div className="bg-white/5 border border-white/10 rounded-xl px-4 py-3.5 backdrop-blur-sm">
            <div className="flex items-center justify-between text-xs">
              <span className="text-slate-300 font-medium">Remediation Verification Rate</span>
              <span className="font-mono font-semibold text-emerald-300 text-sm">
                {kpis.remediationCompletionRate}%
              </span>
            </div>
            <div className="w-full h-1.5 bg-white/10 rounded-full mt-2.5 overflow-hidden">
              <div
                className="h-full bg-gradient-to-r from-emerald-500 to-teal-300 rounded-full transition-all duration-500"
                style={{ width: `${kpis.remediationCompletionRate}%` }}
              />
            </div>
            <div className="mt-1.5 text-[11px] text-slate-400">
              {kpis.verifiedRepairs} verified closures • {kpis.pendingRepairs} currently in progress
            </div>
          </div>
        </div>
      </div>

      {/* Primary 4-Card KPI Bento Grid */}
      <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
        {primaryKpis.map((card) => (
          <Link
            key={card.label}
            to={card.to}
            className="glass-panel glass-panel-hover rounded-2xl p-5 flex flex-col justify-between group"
          >
            <div className="flex items-center justify-between">
              <span className="text-xs font-medium text-slate-500">{card.label}</span>
              <div className={`w-8 h-8 rounded-xl border flex items-center justify-center ${card.tone}`}>
                <card.icon className="w-4 h-4" />
              </div>
            </div>
            <div className="mt-3">
              <div className={`text-3xl font-semibold tracking-tight font-mono ${card.valueTone}`}>
                {card.value}
              </div>
              <div className="flex items-center justify-between mt-1.5">
                <span className="text-[11px] text-slate-500">{card.sub}</span>
                <ChevronRight className="w-3.5 h-3.5 text-slate-300 group-hover:text-blue-600 group-hover:translate-x-0.5 transition-all" />
              </div>
            </div>
          </Link>
        ))}
      </div>

      {/* Compact Secondary Portfolio Strip */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        {portfolioPills.map((pill) => (
          <Link
            key={pill.label}
            to={pill.to}
            className="glass-panel hover:bg-white/90 rounded-xl px-4 py-3 flex items-center justify-between transition-colors"
          >
            <span className="flex items-center gap-2 text-xs text-slate-600 font-medium">
              <pill.icon className="w-3.5 h-3.5 text-slate-400" />
              {pill.label}
            </span>
            <span className="font-mono text-sm font-semibold text-slate-950">{pill.value}</span>
          </Link>
        ))}
      </div>

      {/* Analytics Row: Monthly Performance + Centered Compliance Donut */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <div className="lg:col-span-2 glass-panel rounded-2xl p-5 sm:p-6">
          <div className="flex flex-wrap items-center justify-between gap-2 mb-5">
            <div>
              <h2 className="text-sm font-semibold text-slate-950">
                Inspection & Verification Velocity
              </h2>
              <p className="text-xs text-slate-500 mt-0.5">
                Live monthly throughput across inspections, deficiencies, and verified repairs
              </p>
            </div>
            <div className="flex items-center gap-3 text-[11px] text-slate-500">
              <span className="inline-flex items-center gap-1.5">
                <span className="w-2.5 h-2.5 rounded-sm bg-blue-600" /> Inspections
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="w-2.5 h-2.5 rounded-sm bg-rose-500" /> Deficiencies
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="w-2.5 h-2.5 rounded-sm bg-emerald-500" /> Verified
              </span>
            </div>
          </div>

          <div className="h-64">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={charts.monthlyTrend} barGap={4}>
                <CartesianGrid strokeDasharray="3 3" stroke="rgba(148,163,184,0.2)" vertical={false} />
                <XAxis dataKey="label" tick={{ fontSize: 12, fill: '#64748b' }} axisLine={false} tickLine={false} />
                <YAxis allowDecimals={false} tick={{ fontSize: 12, fill: '#64748b' }} axisLine={false} tickLine={false} />
                <Tooltip
                  cursor={{ fill: 'rgba(37,99,235,0.05)' }}
                  contentStyle={{
                    borderRadius: '12px',
                    border: '1px solid rgba(148,163,184,0.28)',
                    background: 'rgba(255,255,255,0.96)',
                    boxShadow: '0 10px 25px -10px rgba(15,23,42,0.18)',
                    fontSize: '12px',
                  }}
                />
                <Bar dataKey="inspections" name="Inspections" fill="#2563eb" radius={[6, 6, 0, 0]} maxBarSize={24} />
                <Bar dataKey="deficiencies" name="Deficiencies" fill="#f43f5e" radius={[6, 6, 0, 0]} maxBarSize={24} />
                <Bar dataKey="verified" name="Verified Repairs" fill="#10b981" radius={[6, 6, 0, 0]} maxBarSize={24} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Compliance Donut with Center Stat */}
        <div className="glass-panel rounded-2xl p-5 sm:p-6 flex flex-col justify-between">
          <div>
            <h2 className="text-sm font-semibold text-slate-950">Assembly Compliance Mix</h2>
            <p className="text-xs text-slate-500 mt-0.5">Live inventory status across all doors</p>
          </div>

          <div className="relative h-52 my-2">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={charts.doorStatusCounts}
                  dataKey="value"
                  nameKey="name"
                  cx="50%"
                  cy="50%"
                  innerRadius={56}
                  outerRadius={80}
                  paddingAngle={3}
                  strokeWidth={0}
                >
                  {charts.doorStatusCounts.map((_: any, idx: number) => (
                    <Cell key={idx} fill={PIE_COLORS[idx % PIE_COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip
                  contentStyle={{
                    borderRadius: '10px',
                    border: '1px solid rgba(148,163,184,0.28)',
                    fontSize: '12px',
                  }}
                />
              </PieChart>
            </ResponsiveContainer>
            <div className="pointer-events-none absolute inset-0 flex flex-col items-center justify-center">
              <span className="text-2xl font-mono font-bold text-slate-950">{kpis.doorsCount}</span>
              <span className="text-[10px] uppercase tracking-wider text-slate-400 font-semibold">
                Total Doors
              </span>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2 pt-2 border-t border-slate-200/60">
            {charts.doorStatusCounts.map((item: any, idx: number) => (
              <div key={item.name} className="flex items-center justify-between text-xs px-2 py-1 rounded-lg bg-white/60">
                <span className="flex items-center gap-1.5 text-slate-600 truncate">
                  <span
                    className="w-2 h-2 rounded-full shrink-0"
                    style={{ backgroundColor: PIE_COLORS[idx % PIE_COLORS.length] }}
                  />
                  <span className="truncate">{item.name}</span>
                </span>
                <span className="font-mono font-semibold text-slate-900">{item.value}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Bottom Operational Grid: Priority Queue + Deficiency Categories + Audit Timeline */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-5">
        <div className="lg:col-span-2 space-y-5">
          {/* Priority Queue Table */}
          <div className="glass-panel rounded-2xl overflow-hidden">
            <div className="px-5 py-4 border-b border-slate-200/70 flex items-center justify-between bg-white/40">
              <div>
                <h2 className="text-sm font-semibold text-slate-950">Priority Operational Queue</h2>
                <p className="text-xs text-slate-500">Overdue repairs and scheduled inspections pinned first</p>
              </div>
              <Link to="/deficiencies" className="text-xs font-semibold text-blue-600 hover:text-blue-800">
                View all →
              </Link>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="bg-slate-50/75 border-b border-slate-200/70 text-slate-500 font-medium">
                  <tr>
                    <th className="px-4 py-2.5">Code</th>
                    <th className="px-4 py-2.5">Task & Facility</th>
                    <th className="px-4 py-2.5">Assigned</th>
                    <th className="px-4 py-2.5">Due</th>
                    <th className="px-4 py-2.5">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200/50">
                  {upcomingTasks.length === 0 ? (
                    <tr>
                      <td colSpan={5} className="px-4 py-10 text-center text-slate-400">
                        All scheduled inspections and deficiencies are up to date.
                      </td>
                    </tr>
                  ) : (
                    upcomingTasks.map((t: any) => (
                      <tr key={t.id} className="hover:bg-white/80 transition-colors">
                        <td className="px-4 py-3 whitespace-nowrap">
                          <div className="font-mono font-semibold text-slate-950">{t.code}</div>
                          <div className="text-[10px] uppercase tracking-wider text-slate-400">{t.type}</div>
                        </td>
                        <td className="px-4 py-3">
                          <Link to={t.link} className="font-medium text-slate-800 hover:text-blue-600 line-clamp-1">
                            {t.title}
                          </Link>
                          <div className="text-[11px] text-slate-500">{t.building}</div>
                        </td>
                        <td className="px-4 py-3 text-slate-600 whitespace-nowrap">{t.assignee}</td>
                        <td className="px-4 py-3 whitespace-nowrap font-mono text-[11px]">
                          <span className={t.overdue ? 'text-rose-600 font-semibold' : 'text-slate-600'}>
                            {t.dueDate || 'Unscheduled'}
                            {t.overdue ? ' • LATE' : ''}
                          </span>
                        </td>
                        <td className="px-4 py-3 whitespace-nowrap">
                          <StatusBadge status={t.status} />
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </div>

          {/* Deficiency Category Breakdown + Recurring Reminders */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-5">
            <div className="glass-panel rounded-2xl p-5">
              <div className="flex items-center gap-2 mb-3.5">
                <Layers className="w-4 h-4 text-blue-600" />
                <h3 className="text-sm font-semibold text-slate-950">Top Deficiency Categories</h3>
              </div>
              {(charts.deficienciesByCategory || []).length === 0 ? (
                <div className="text-xs text-slate-400 py-6 text-center">No deficiencies recorded in range.</div>
              ) : (
                <div className="space-y-2.5">
                  {charts.deficienciesByCategory.slice(0, 5).map((cat: any) => {
                    const maxVal = Math.max(...charts.deficienciesByCategory.map((c: any) => c.count), 1);
                    const pct = Math.round((cat.count / maxVal) * 100);
                    return (
                      <div key={cat.category} className="space-y-1">
                        <div className="flex items-center justify-between text-xs">
                          <span className="font-medium text-slate-700">{cat.category}</span>
                          <span className="font-mono font-semibold text-slate-900">{cat.count}</span>
                        </div>
                        <div className="w-full h-1.5 bg-slate-200/70 rounded-full overflow-hidden">
                          <div className="h-full bg-blue-600 rounded-full" style={{ width: `${pct}%` }} />
                        </div>
                      </div>
                    );
                  })}
                </div>
              )}
            </div>

            <div className="glass-panel rounded-2xl p-5">
              <div className="flex items-center justify-between mb-3.5">
                <div className="flex items-center gap-2">
                  <CalendarClock className="w-4 h-4 text-blue-600" />
                  <h3 className="text-sm font-semibold text-slate-950">Due Within 30 Days</h3>
                </div>
                <Link to="/doors" className="text-[11px] font-medium text-blue-600 hover:underline">
                  Registry
                </Link>
              </div>
              {recurringReminders.length === 0 ? (
                <div className="text-xs text-slate-400 py-6 text-center">No recurring doors due within 30 days.</div>
              ) : (
                <div className="space-y-2">
                  {recurringReminders.slice(0, 4).map((rem: any) => (
                    <div
                      key={rem.id}
                      className="flex items-center justify-between p-2.5 rounded-xl bg-white/75 border border-slate-200/70 text-xs"
                    >
                      <div className="min-w-0">
                        <span className="font-mono font-semibold text-slate-900">{rem.door_code}</span>
                        <div className="text-[11px] text-slate-500 truncate">{rem.building}</div>
                      </div>
                      <span className="font-mono text-[11px] font-semibold text-blue-700 shrink-0 ml-2">
                        {rem.next_inspection_due}
                      </span>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        </div>

        {/* Right Column: Chronological Audit Timeline */}
        <div className="glass-panel rounded-2xl overflow-hidden flex flex-col">
          <div className="px-5 py-4 border-b border-slate-200/70 bg-white/40 flex items-center justify-between">
            <div className="flex items-center gap-2">
              <Activity className="w-4 h-4 text-blue-600" />
              <h2 className="text-sm font-semibold text-slate-950">Chronological Audit Log</h2>
            </div>
            <Link to="/team" className="text-[11px] text-blue-600 font-semibold hover:underline">
              Full Log
            </Link>
          </div>
          <div className="p-4 flex-1 max-h-[540px] overflow-y-auto">
            {recentActivity.length === 0 ? (
              <div className="p-6 text-center text-xs text-slate-400">No audit entries recorded yet.</div>
            ) : (
              <div className="relative pl-4 border-l border-slate-200 space-y-4">
                {recentActivity.map((log: any) => (
                  <div key={log.id} className="relative">
                    <span className="w-2 h-2 rounded-full bg-blue-600 ring-4 ring-white absolute -left-[20.5px] top-1.5" />
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-xs font-semibold text-slate-900">{log.actor_name}</span>
                      <span className="text-[10px] text-slate-400 font-mono">
                        {new Date(log.created_at).toLocaleDateString()}
                      </span>
                    </div>
                    <div className="text-[11px] font-mono text-blue-700 mt-0.5">{log.action}</div>
                    {log.details && Object.keys(log.details).length > 0 && (
                      <div className="text-[11px] text-slate-500 mt-0.5 truncate">
                        {Object.entries(log.details)
                          .slice(0, 2)
                          .map(([k, v]) => `${k}: ${v}`)
                          .join(' • ')}
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </div>
    </motion.div>
  );
}
