
function Header() {
  return (
    <header className="flex flex-wrap items-center justify-between gap-4 border-b border-slate-200 bg-white px-8 py-5">
      <div>
        <h2 className="text-xl font-semibold text-slate-900">
          Overview
        </h2>
        <p className="mt-1 text-sm text-slate-500">
          Monitor your simulated trading environment.
        </p>
      </div>

      <div className="flex items-center gap-3">
        <span className="flex items-center gap-2 rounded-full bg-green-50 px-3 py-2 text-xs font-medium text-green-700">
          <span className="h-2 w-2 rounded-full bg-green-500" />
          Systems operational
        </span>

        <div className="rounded-lg border border-slate-200 px-3 py-2 text-sm text-slate-600">
          Demo Account
        </div>
      </div>
    </header>
  )
}

export default Header
