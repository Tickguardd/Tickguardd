
const navigationItems = [
  { label: 'Overview', active: true },
  { label: 'Markets', active: false },
  { label: 'Orders', active: false },
  { label: 'Trade History', active: false },
  { label: 'Analytics', active: false },
]

function Sidebar() {
  return (
    <aside className="flex min-h-screen w-64 flex-col border-r border-slate-200 bg-white px-5 py-6">
      <div className="mb-10">
        <h1 className="text-2xl font-bold tracking-tight text-slate-900">
          Tickguard<span className="text-green-600">d</span>
        </h1>
        <p className="mt-1 text-xs text-slate-500">
          Trading Operations Platform
        </p>
      </div>

      <p className="mb-3 text-xs font-semibold uppercase tracking-wider text-slate-400">
        Workspace
      </p>

      <nav aria-label="Main navigation" className="space-y-1">
        {navigationItems.map((item) => (
          <a
            key={item.label}
            href="#"
            aria-current={item.active ? 'page' : undefined}
            className={`block rounded-lg px-4 py-3 text-sm font-medium transition ${
              item.active
                ? 'bg-green-50 text-green-700'
                : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
            }`}
          >
            {item.label}
          </a>
        ))}
      </nav>

      <div className="mt-auto rounded-xl border border-green-100 bg-green-50 p-4">
        <p className="text-sm font-semibold text-green-800">
          Simulation Environment
        </p>
        <p className="mt-1 text-xs text-green-700">
          No real trades or money involved.
        </p>
      </div>
    </aside>
  )
}

export default Sidebar
