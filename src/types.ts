export type Category = { id: string; name: string; count: number }
export type Product = { id: string; name: string; price: number; veg?: boolean; imageUrl?: string; categoryId: string; discountPct?: number }
export type CartItem = { product: Product; qty: number }


