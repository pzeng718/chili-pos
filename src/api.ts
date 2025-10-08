import { supabase } from './lib/supabaseClient'

export type Category = { id: string; slug: string; name: string; position: number }
export type Product = { id: string; name: string; price: number; veg: boolean; image_url: string | null; discount_pct: number | null; category_id: string | null }

export async function fetchCategories(): Promise<Category[]> {
  if (!supabase) return [
    { id: 'all', slug: 'all', name: 'All', position: 0 },
    { id: 'breakfast', slug: 'breakfast', name: 'Breakfast', position: 1 },
    { id: 'soups', slug: 'soups', name: 'Soups', position: 2 },
    { id: 'pasta', slug: 'pasta', name: 'Pasta', position: 3 },
    { id: 'main', slug: 'main', name: 'Main Course', position: 4 },
    { id: 'burgers', slug: 'burgers', name: 'Burgers', position: 5 },
  ]
  const { data, error } = await supabase.from('categories').select('*').order('position')
  if (error) throw error
  return data as any
}

export async function fetchProducts(): Promise<Product[]> {
  if (!supabase) return [
    { id: '1', name: 'Tasty Vegetable Salad Healthy Diet', price: 17.99, veg: true, image_url: null, discount_pct: 20, category_id: 'all' },
    { id: '2', name: 'Original Chess Meat Burger With Chips', price: 23.99, veg: false, image_url: null, discount_pct: null, category_id: 'breakfast' },
    { id: '3', name: 'Tacos Salsa With Chickens Grilled', price: 14.99, veg: false, image_url: null, discount_pct: null, category_id: 'soups' },
    { id: '4', name: 'Fresh Orange Juice With Basil Seed', price: 12.99, veg: true, image_url: null, discount_pct: null, category_id: 'pasta' },
    { id: '5', name: 'Meat Sushi Maki Tuna, Ship And Other', price: 9.99, veg: false, image_url: null, discount_pct: null, category_id: 'main' },
    { id: '6', name: 'Original Chess Burger With French Fries', price: 10.59, veg: true, image_url: null, discount_pct: 20, category_id: 'burgers' },
  ]
  const { data, error } = await supabase.from('products').select('*')
  if (error) throw error
  return data as any
}


