import { useState } from 'react'
import { BrowserRouter, Link, Route, Routes, useSearchParams } from 'react-router-dom'
import { ShoppingCart, UtensilsCrossed, LayoutList, Clock, Settings as SettingsIcon, Home, QrCode, CreditCard, Wallet } from 'lucide-react'
import './index.css'

type Category = { id: string; name: string; count: number }
type Product = { id: string; name: string; price: number; veg?: boolean; imageUrl?: string; categoryId: string; discountPct?: number }
type CartItem = { product: Product; qty: number }

const dummyCategories: Category[] = [
  { id: 'all', name: 'All', count: 235 },
  { id: 'breakfast', name: 'Breakfast', count: 19 },
  { id: 'soups', name: 'Soups', count: 8 },
  { id: 'pasta', name: 'Pasta', count: 14 },
  { id: 'main', name: 'Main Course', count: 27 },
  { id: 'burgers', name: 'Burgers', count: 13 },
]

const dummyProducts: Product[] = Array.from({ length: 24 }).map((_, i) => {
  const base: Product = {
    id: `p-${i + 1}`,
    name: [
      'Tasty Vegetable Salad Healthy Diet',
      'Original Chess Meat Burger With Chips',
      'Tacos Salsa With Chickens Grilled',
      'Fresh Orange Juice With Basil Seed',
      'Meat Sushi Maki Tuna, Ship And Other',
      'Original Chess Burger With French Fries',
    ][i % 6],
    price: [17.99, 23.99, 14.99, 12.99, 9.99, 10.59][i % 6],
    veg: i % 3 !== 1,
    imageUrl: '/placeholder.png',
    categoryId: ['all','breakfast','soups','pasta','main','burgers'][i % 6],
    discountPct: i % 5 === 0 ? 20 : undefined,
  }
  return base
})

function Sidebar() {
  const nav = [
    { to: '/', label: 'Menu', icon: <Home size={18} /> },
    { to: '/table-services', label: 'Table Services', icon: <LayoutList size={18} /> },
    { to: '/reservation', label: 'Reservation', icon: <Clock size={18} /> },
    { to: '/delivery', label: 'Delivery', icon: <UtensilsCrossed size={18} /> },
    { to: '/accounting', label: 'Accounting', icon: <Wallet size={18} /> },
    { to: '/settings', label: 'Settings', icon: <SettingsIcon size={18} /> },
  ]
  return (
    <div className="sidebar h-full border bg-white" style={{ width: 220 }}>
      <div className="p-4" style={{ borderBottom: '1px solid #e2e8f0' }}>
        <div className="font-bold text-lg">CHILI POS</div>
      </div>
      <div className="p-3 scroll" style={{ height: 'calc(100% - 64px)' }}>
        {nav.map((n) => (
          <Link key={n.to} to={n.to} className="flex items-center gap-3 p-3 rounded hover:bg-muted" style={{ color: '#0f172a', textDecoration: 'none' }}>
            {n.icon}
            <span>{n.label}</span>
          </Link>
        ))}
        <div style={{ position: 'absolute', bottom: 12 }} className="px-3 muted">
          <button className="btn ghost">Logout</button>
        </div>
      </div>
    </div>
  )
}

function Quantity({ value, onChange }: { value: number; onChange: (v: number) => void }) {
  return (
    <div className="flex items-center gap-2">
      <button className="btn icon" onClick={() => onChange(Math.max(0, value - 1))}>-</button>
      <div style={{ width: 20, textAlign: 'center' }}>{value}</div>
      <button className="btn icon" onClick={() => onChange(value + 1)}>+</button>
    </div>
  )
}

function ProductCard({ product, onAdd }: { product: Product; onAdd: (p: Product) => void }) {
  return (
    <div className="card p-3" style={{ display: 'flex', gap: 12, position: 'relative' }}>
      <div className="rounded bg-muted" style={{ height: 120, width: '100%' }} />
      <div className="flex items-center justify-between">
        <div style={{ width: '100%' }}>
          <div className="text-sm font-semibold" style={{ minHeight: 40 }}>{product.name}</div>
          <div className="flex items-center justify-between">
            <div className="text-primary font-bold">${product.price.toFixed(2)}</div>
            <div className="flex items-center gap-2">
              {product.veg ? <span className="chip" style={{ color: '#16a34a' }}>Veg</span> : <span className="chip muted">Non Veg</span>}
              <button className="btn" onClick={() => onAdd(product)}>Add</button>
            </div>
          </div>
        </div>
      </div>
      {product.discountPct && (
        <div className="chip text-2xs" style={{ position: 'absolute', top: 6, left: 6, background: '#dcfce7', borderColor: '#86efac', color: '#166534' }}>{product.discountPct}% Off</div>
      )}
    </div>
  )
}

function POSPage() {
  const [params, setParams] = useSearchParams()
  const active = params.get('cat') ?? 'all'
  const [cart, setCart] = useState<CartItem[]>([])
  const addToCart = (product: Product) => {
    setCart((c) => {
      const found = c.find((ci) => ci.product.id === product.id)
      if (found) return c.map((ci) => (ci.product.id === product.id ? { ...ci, qty: ci.qty + 1 } : ci))
      return [...c, { product, qty: 1 }]
    })
  }
  const setQty = (id: string, qty: number) => setCart((c) => c.map((ci) => (ci.product.id === id ? { ...ci, qty } : ci)).filter((ci) => ci.qty > 0))
  const subTotal = cart.reduce((s, ci) => s + ci.qty * ci.product.price, 0)
  const tax = subTotal * 0.05
  const total = subTotal + tax

  const products = dummyProducts.filter((p) => active === 'all' || p.categoryId === active)
  const [dineType, setDineType] = useState<'Dine in' | 'Take Away' | 'Delivery'>('Dine in')

  return (
    <div className="flex" style={{ height: '100%' }}>
      <Sidebar />
      <div className="flex" style={{ flex: 1 }}>
        <div className="scroll" style={{ flex: 2, height: '100vh' }}>
          <div className="p-4" style={{ position: 'sticky', top: 0, background: '#f8fafc', zIndex: 10 }}>
            <div className="flex items-center justify-between">
              <input placeholder="Search Product here..." className="p-3 rounded border w-full" />
              <div className="muted px-4">Table 4 <span className="muted-2">Floyd Miles</span></div>
            </div>
            <div className="flex gap-3 py-3">
              {dummyCategories.map((c) => (
                <button key={c.id} className={`btn ${active === c.id ? 'primary' : 'ghost'}`} onClick={() => setParams({ cat: c.id })}>
                  <div className="flex items-center gap-2">
                    <span>{c.name}</span>
                    <span className="chip muted-2" style={{ background: active === c.id ? '#22c55e' : '#fff', color: active === c.id ? 'white' : '#475569', borderColor: active === c.id ? '#22c55e' : '#e2e8f0' }}>{c.count} Items</span>
                  </div>
                </button>
              ))}
            </div>
          </div>

          <div className="p-4 grid grid-cols-3">
            {products.map((p) => (
              <ProductCard key={p.id} product={p} onAdd={addToCart} />
            ))}
          </div>
        </div>
        <div className="border bg-white" style={{ width: 420, height: '100vh', position: 'sticky', right: 0, top: 0 }}>
          <div className="p-4" style={{ borderBottom: '1px solid #e2e8f0' }}>
            <div className="text-lg font-semibold">Table 4</div>
            <div className="muted text-sm">Floyd Miles</div>
            <div className="flex gap-2 py-3">
              {(['Dine in', 'Take Away', 'Delivery'] as const).map((t) => (
                <button key={t} className={`chip ${dineType === t ? 'text-primary' : ''}`} onClick={() => setDineType(t)}>{t}</button>
              ))}
            </div>
          </div>
          <div className="scroll" style={{ height: 'calc(100vh - 280px)' }}>
            <div className="p-4">
              {cart.map((ci) => (
                <div key={ci.product.id} className="flex items-center justify-between p-3 border rounded-md mb-2">
                  <div>
                    <div className="font-medium text-sm" style={{ maxWidth: 220 }}>{ci.product.name}</div>
                    <div className="text-xs muted">${ci.product.price.toFixed(2)}</div>
                  </div>
                  <Quantity value={ci.qty} onChange={(v) => setQty(ci.product.id, v)} />
                </div>
              ))}
            </div>
          </div>
          <div className="p-4" style={{ borderTop: '1px solid #e2e8f0' }}>
            <div className="flex items-center justify-between py-1"><span className="muted">Sub Total</span><span>${subTotal.toFixed(2)}</span></div>
            <div className="flex items-center justify-between py-1"><span className="muted">Tax 5%</span><span>${tax.toFixed(2)}</span></div>
            <div className="divider" />
            <div className="flex items-center justify-between py-2 font-semibold"><span>Total Amount</span><span>${total.toFixed(2)}</span></div>
            <div className="flex items-center gap-2 py-2">
              <button className="chip"><Wallet size={16}/> Cash</button>
              <button className="chip"><CreditCard size={16}/> Credit/Debit Card</button>
              <button className="chip"><QrCode size={16}/> QR Code</button>
            </div>
            <button className="btn primary w-full"><ShoppingCart size={18}/> Place Order</button>
          </div>
        </div>
      </div>
    </div>
  )
}

function Placeholder({ title, desc }: { title: string; desc: string }) {
  return (
    <div className="flex items-center justify-center" style={{ height: '100vh', width: '100%' }}>
      <div className="card p-6">
        <div className="text-xl font-semibold">{title}</div>
        <div className="muted">{desc}</div>
        <Link className="btn primary" to="/">Back to POS</Link>
      </div>
    </div>
  )
}

export default function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/" element={<POSPage />} />
        <Route path="/table-services" element={<Placeholder title="Table Services" desc="Manage tables, merge/split, move orders." />} />
        <Route path="/reservation" element={<Placeholder title="Reservation" desc="Schedule and manage reservations." />} />
        <Route path="/delivery" element={<Placeholder title="Delivery" desc="Track deliveries and couriers." />} />
        <Route path="/accounting" element={<Placeholder title="Accounting" desc="Sales, taxes, settlements, reports." />} />
        <Route path="/settings" element={<Placeholder title="Settings" desc="Tax rates, menu, users, printers." />} />
      </Routes>
    </BrowserRouter>
  )
}

