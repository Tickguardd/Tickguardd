
const buyOrders = [
  { price: '67,420.50', quantity: '0.85' },
  { price: '67,415.20', quantity: '1.20' },
  { price: '67,410.00', quantity: '0.65' },
  { price: '67,405.80', quantity: '2.10' },
]

const sellOrders = [
  { price: '67,430.00', quantity: '0.70' },
  { price: '67,435.50', quantity: '1.45' },
  { price: '67,440.20', quantity: '0.90' },
  { price: '67,445.00', quantity: '1.80' },
]

function OrderBook() {
  return (
    <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
      <div className="mb-5 flex items-center justify-between">
        <div>
          <h3 className="text-lg font-semibold text-slate-900">
            Order Book
          </h3>
          <p className="mt-1 text-xs text-slate-500">
            BTC/USD · Simulated data
          </p>
        </div>
        <span className="rounded-md bg-slate-100 px-3 py-1 text-xs text-slate-600">
          Demo
        </span>
      </div>

      <div className="mb-3 grid grid-cols-3 text-xs font-semibold uppercase text-slate-400">
        <span>Price (USD)</span>
        <span className="text-right">Quantity</span>
        <span className="text-right">Side</span>
      </div>

      <div className="space-y-3">
        {sellOrders.map((order) => (
          <div
            key={order.price}
            className="grid grid-cols-3 text-sm"
          >
            <span className="font-medium text-red-600">
              ${order.price}
            </span>
            <span className="text-right text-slate-600">
              {order.quantity}
            </span>
            <span className="text-right text-red-600">Sell</span>
          </div>
        ))}
      </div>

      <div className="my-5 border-y border-slate-200 py-3 text-center">
        <p className="text-xs text-slate-400">Spread midpoint</p>
        <p className="mt-1 text-xl font-semibold text-slate-900">
          $67,425.25
        </p>
      </div>

      <div className="space-y-3">
        {buyOrders.map((order) => (
          <div
            key={order.price}
            className="grid grid-cols-3 text-sm"
          >
            <span className="font-medium text-green-600">
              ${order.price}
            </span>
            <span className="text-right text-slate-600">
              {order.quantity}
            </span>
            <span className="text-right text-green-600">Buy</span>
          </div>
        ))}
      </div>
    </section>
  )
}

export default OrderBook
