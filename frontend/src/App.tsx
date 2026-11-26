
import Sidebar from './components/Sidebar'
import Header from './components/Header'
import OrderBook from './components/OrderBook'
import OrderEntry from './components/OrderEntry'
import './App.css'

const marketData = [
  { symbol: 'BTC/USD', price: '$67,420.50', change: '+2.45%' },
  { symbol: 'ETH/USD', price: '$3,520.80', change: '+1.82%' },
  { symbol: 'SOL/USD', price: '$145.20', change: '-0.64%' },
]

function App() {
  return (
    <div className="flex min-h-screen bg-slate-50">
      <Sidebar />

      <main className="min-w-0 flex-1">
        <Header />

        <section className="p-8">
          <div className="mb-8">
            <h2 className="text-2xl font-semibold text-slate-900">
              Market Overview
            </h2>
            <p className="mt-2 text-sm text-slate-500">
              Simulated market prices for demonstration purposes.
            </p>
          </div>

          <div className="grid grid-cols-1 gap-5 md:grid-cols-3">
            {marketData.map((market) => (
              <div
                key={market.symbol}
                className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm"
              >
                <p className="text-sm font-medium text-slate-500">
                  {market.symbol}
                </p>

                <p className="mt-3 text-2xl font-semibold text-slate-900">
                  {market.price}
                </p>

                <p
                  className={`mt-2 text-sm font-medium ${
                    market.change.startsWith('+')
                      ? 'text-green-600'
                      : 'text-red-600'
                  }`}
                >
                  {market.change}
                </p>
              </div>
            ))}
          </div>

          <div className="mt-8 grid grid-cols-1 gap-5 lg:grid-cols-2">
            <OrderBook />
            <OrderEntry />
          </div>
        </section>
      </main>
    </div>
  )
}

export default App
