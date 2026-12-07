
import { useState } from 'react'

type OrderSide = 'BUY' | 'SELL'

function OrderEntry() {
  const [symbol, setSymbol] = useState('BTC/USD')
  const [side, setSide] = useState<OrderSide>('BUY')
  const [quantity, setQuantity] = useState('')
  const [price, setPrice] = useState('')
  const [message, setMessage] = useState('')

  function handleSubmit(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault()
    setMessage('')

    const parsedQuantity = Number(quantity)
    const parsedPrice = Number(price)

    if (!Number.isFinite(parsedQuantity) || parsedQuantity <= 0) {
      setMessage('Enter a valid quantity greater than zero.')
      return
    }

    if (!Number.isFinite(parsedPrice) || parsedPrice <= 0) {
      setMessage('Enter a valid price greater than zero.')
      return
    }

    setMessage(
      `Simulated ${side} order submitted: ${parsedQuantity} ${symbol} at $${parsedPrice.toLocaleString()}.`
    )

    setQuantity('')
    setPrice('')
  }

  return (
    <section className="rounded-xl border border-slate-200 bg-white p-6 shadow-sm">
      <div className="mb-6">
        <h3 className="text-lg font-semibold text-slate-900">
          Order Entry
        </h3>
        <p className="mt-1 text-sm text-slate-500">
          Place a simulated limit order.
        </p>
      </div>

      <form onSubmit={handleSubmit} className="space-y-5">
        <div>
          <label htmlFor="symbol" className="mb-2 block text-sm font-medium text-slate-700">
            Trading pair
          </label>

          <select
            id="symbol"
            value={symbol}
            onChange={(event) => setSymbol(event.target.value)}
            className="w-full rounded-lg border border-slate-300 bg-white px-3 py-3 text-sm text-slate-900"
          >
            <option value="BTC/USD">BTC/USD</option>
            <option value="ETH/USD">ETH/USD</option>
            <option value="SOL/USD">SOL/USD</option>
          </select>
        </div>

        <div>
          <span className="mb-2 block text-sm font-medium text-slate-700">
            Order side
          </span>

          <div className="grid grid-cols-2 gap-3">
            <button
              type="button"
              onClick={() => setSide('BUY')}
              aria-pressed={side === 'BUY'}
              className={`rounded-lg py-3 text-sm font-semibold ${
                side === 'BUY'
                  ? 'bg-green-600 text-white'
                  : 'border border-slate-300 text-slate-600'
              }`}
            >
              Buy
            </button>

            <button
              type="button"
              onClick={() => setSide('SELL')}
              aria-pressed={side === 'SELL'}
              className={`rounded-lg py-3 text-sm font-semibold ${
                side === 'SELL'
                  ? 'bg-red-600 text-white'
                  : 'border border-slate-300 text-slate-600'
              }`}
            >
              Sell
            </button>
          </div>
        </div>

        <div>
          <label htmlFor="quantity" className="mb-2 block text-sm font-medium text-slate-700">
            Quantity
          </label>

          <input
            id="quantity"
            type="number"
            min="0.00000001"
            step="any"
            required
            value={quantity}
            onChange={(event) => setQuantity(event.target.value)}
            placeholder="Enter quantity"
            className="w-full rounded-lg border border-slate-300 px-3 py-3 text-sm text-slate-900"
          />
        </div>

        <div>
          <label htmlFor="price" className="mb-2 block text-sm font-medium text-slate-700">
            Limit price (USD)
          </label>

          <input
            id="price"
            type="number"
            min="0.01"
            step="any"
            required
            value={price}
            onChange={(event) => setPrice(event.target.value)}
            placeholder="Enter limit price"
            className="w-full rounded-lg border border-slate-300 px-3 py-3 text-sm text-slate-900"
          />
        </div>

        {message && (
          <p
            role="status"
            className="rounded-lg bg-green-50 p-3 text-sm text-green-700"
          >
            {message}
          </p>
        )}

        <button
          type="submit"
          className={`w-full rounded-lg py-3 text-sm font-semibold text-white ${
            side === 'BUY'
              ? 'bg-green-600 hover:bg-green-700'
              : 'bg-red-600 hover:bg-red-700'
          }`}
        >
          Submit Simulated {side} Order
        </button>
      </form>

      <p className="mt-4 text-xs text-slate-400">
        Simulation only. No real transactions are executed.
      </p>
    </section>
  )
}

export default OrderEntry
