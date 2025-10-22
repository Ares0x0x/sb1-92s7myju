/*
  # Inventory and POS System Database Schema

  ## Overview
  Complete database schema for inventory management and point-of-sale system including products, categories, sales transactions, and stock management.

  ## New Tables

  ### 1. Categories
  - `id` (uuid, primary key) - Unique category identifier
  - `name` (text, not null) - Category name
  - `description` (text) - Category description
  - `created_at` (timestamptz) - Record creation timestamp

  ### 2. Products
  - `id` (uuid, primary key) - Unique product identifier
  - `name` (text, not null) - Product name
  - `sku` (text, unique, not null) - Stock keeping unit code
  - `description` (text) - Product description
  - `category_id` (uuid) - Foreign key to categories
  - `price` (decimal, not null) - Product selling price
  - `cost` (decimal, not null) - Product cost price
  - `stock_quantity` (integer, not null) - Current stock level
  - `low_stock_threshold` (integer) - Alert threshold for low stock
  - `barcode` (text) - Product barcode
  - `image_url` (text) - Product image URL
  - `is_active` (boolean) - Whether product is active
  - `created_at` (timestamptz) - Record creation timestamp
  - `updated_at` (timestamptz) - Record update timestamp

  ### 3. Sales
  - `id` (uuid, primary key) - Unique sale identifier
  - `sale_number` (text, unique, not null) - Human-readable sale number
  - `total_amount` (decimal, not null) - Total sale amount
  - `tax_amount` (decimal) - Tax amount
  - `discount_amount` (decimal) - Discount amount
  - `payment_method` (text) - Payment method (cash, card, etc.)
  - `status` (text) - Sale status (completed, refunded, etc.)
  - `notes` (text) - Additional notes
  - `created_at` (timestamptz) - Sale timestamp
  - `completed_at` (timestamptz) - Completion timestamp

  ### 4. Sale Items
  - `id` (uuid, primary key) - Unique sale item identifier
  - `sale_id` (uuid, not null) - Foreign key to sales
  - `product_id` (uuid, not null) - Foreign key to products
  - `product_name` (text, not null) - Product name at time of sale
  - `quantity` (integer, not null) - Quantity sold
  - `unit_price` (decimal, not null) - Price per unit at time of sale
  - `subtotal` (decimal, not null) - Line item subtotal
  - `created_at` (timestamptz) - Record creation timestamp

  ### 5. Stock Movements
  - `id` (uuid, primary key) - Unique movement identifier
  - `product_id` (uuid, not null) - Foreign key to products
  - `quantity_change` (integer, not null) - Change in quantity (+ or -)
  - `movement_type` (text, not null) - Type (sale, restock, adjustment, return)
  - `reference_id` (uuid) - Reference to related record (sale_id, etc.)
  - `notes` (text) - Movement notes
  - `created_at` (timestamptz) - Movement timestamp

  ## Security
  - Enable Row Level Security on all tables
  - Add policies for public access (suitable for demo/single-user app)
  - In production, these should be restricted to authenticated users

  ## Important Notes
  1. All tables use UUID primary keys for scalability
  2. Timestamps use `timestamptz` for timezone awareness
  3. Foreign keys ensure referential integrity
  4. Stock movements table maintains audit trail
  5. Sale items store product details at time of sale for historical accuracy
*/

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text,
  created_at timestamptz DEFAULT now()
);

-- Create products table
CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  sku text UNIQUE NOT NULL,
  description text,
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  price decimal(10, 2) NOT NULL DEFAULT 0,
  cost decimal(10, 2) NOT NULL DEFAULT 0,
  stock_quantity integer NOT NULL DEFAULT 0,
  low_stock_threshold integer DEFAULT 10,
  barcode text,
  image_url text,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create sales table
CREATE TABLE IF NOT EXISTS sales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sale_number text UNIQUE NOT NULL,
  total_amount decimal(10, 2) NOT NULL DEFAULT 0,
  tax_amount decimal(10, 2) DEFAULT 0,
  discount_amount decimal(10, 2) DEFAULT 0,
  payment_method text DEFAULT 'cash',
  status text DEFAULT 'completed',
  notes text,
  created_at timestamptz DEFAULT now(),
  completed_at timestamptz DEFAULT now()
);

-- Create sale_items table
CREATE TABLE IF NOT EXISTS sale_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sale_id uuid NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE RESTRICT,
  product_name text NOT NULL,
  quantity integer NOT NULL DEFAULT 1,
  unit_price decimal(10, 2) NOT NULL DEFAULT 0,
  subtotal decimal(10, 2) NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

-- Create stock_movements table
CREATE TABLE IF NOT EXISTS stock_movements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  quantity_change integer NOT NULL,
  movement_type text NOT NULL,
  reference_id uuid,
  notes text,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_sku ON products(sku);
CREATE INDEX IF NOT EXISTS idx_products_is_active ON products(is_active);
CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items(sale_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_product ON sale_items(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_product ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_sales_created_at ON sales(created_at);

-- Enable Row Level Security
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE sale_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_movements ENABLE ROW LEVEL SECURITY;

-- Create policies for public access (demo purposes)
-- For production, replace 'anon' with 'authenticated' and add proper user filtering

CREATE POLICY "Public can view categories"
  ON categories FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Public can insert categories"
  ON categories FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can update categories"
  ON categories FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Public can delete categories"
  ON categories FOR DELETE
  TO anon
  USING (true);

CREATE POLICY "Public can view products"
  ON products FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Public can insert products"
  ON products FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can update products"
  ON products FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Public can delete products"
  ON products FOR DELETE
  TO anon
  USING (true);

CREATE POLICY "Public can view sales"
  ON sales FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Public can insert sales"
  ON sales FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can update sales"
  ON sales FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Public can delete sales"
  ON sales FOR DELETE
  TO anon
  USING (true);

CREATE POLICY "Public can view sale_items"
  ON sale_items FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Public can insert sale_items"
  ON sale_items FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can update sale_items"
  ON sale_items FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Public can delete sale_items"
  ON sale_items FOR DELETE
  TO anon
  USING (true);

CREATE POLICY "Public can view stock_movements"
  ON stock_movements FOR SELECT
  TO anon
  USING (true);

CREATE POLICY "Public can insert stock_movements"
  ON stock_movements FOR INSERT
  TO anon
  WITH CHECK (true);

CREATE POLICY "Public can update stock_movements"
  ON stock_movements FOR UPDATE
  TO anon
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Public can delete stock_movements"
  ON stock_movements FOR DELETE
  TO anon
  USING (true);

-- Insert some sample categories
INSERT INTO categories (name, description) VALUES
  ('Electronics', 'Electronic devices and accessories'),
  ('Food & Beverages', 'Food items and drinks'),
  ('Clothing', 'Apparel and accessories'),
  ('Home & Garden', 'Home improvement and garden supplies'),
  ('Office Supplies', 'Office and school supplies')
ON CONFLICT DO NOTHING;

-- Insert some sample products
INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Wireless Mouse', 'ELEC-001', 'Ergonomic wireless mouse with USB receiver', c.id, 29.99, 15.00, 50, 10, '1234567890001', true
FROM categories c WHERE c.name = 'Electronics'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'USB-C Cable', 'ELEC-002', '6ft USB-C charging cable', c.id, 12.99, 5.00, 100, 20, '1234567890002', true
FROM categories c WHERE c.name = 'Electronics'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Coffee Beans 1lb', 'FOOD-001', 'Premium Arabica coffee beans', c.id, 15.99, 8.00, 75, 15, '1234567890003', true
FROM categories c WHERE c.name = 'Food & Beverages'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Green Tea Box', 'FOOD-002', 'Organic green tea, 20 bags', c.id, 8.99, 4.00, 60, 10, '1234567890004', true
FROM categories c WHERE c.name = 'Food & Beverages'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Cotton T-Shirt', 'CLOTH-001', '100% cotton t-shirt, various sizes', c.id, 19.99, 8.00, 120, 25, '1234567890005', true
FROM categories c WHERE c.name = 'Clothing'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Notebook A4', 'OFFICE-001', 'Spiral notebook, 200 pages', c.id, 5.99, 2.50, 150, 30, '1234567890006', true
FROM categories c WHERE c.name = 'Office Supplies'
ON CONFLICT (sku) DO NOTHING;

INSERT INTO products (name, sku, description, category_id, price, cost, stock_quantity, low_stock_threshold, barcode, is_active) 
SELECT 
  'Ballpoint Pen Set', 'OFFICE-002', 'Pack of 10 blue pens', c.id, 7.99, 3.00, 200, 40, '1234567890007', true
FROM categories c WHERE c.name = 'Office Supplies'
ON CONFLICT (sku) DO NOTHING;