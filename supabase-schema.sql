-- ============================================================================
-- Chaudhary Bandhu - Nakshatra Masale
-- Supabase PostgreSQL Schema + Row Level Security (RLS)
-- Run this in your Supabase SQL Editor when enabling Cloud Sync.
-- ============================================================================

-- 1. Products (v1 focuses on 100g Ready to Cook Gravy; extensible for future products/sizes)
CREATE TABLE IF NOT EXISTS products (
  id BIGSERIAL PRIMARY KEY,
  name_en TEXT NOT NULL,
  name_mr TEXT NOT NULL,
  packet_size_grams INTEGER NOT NULL DEFAULT 100 CHECK (packet_size_grams > 0),
  default_price_per_packet NUMERIC(10, 2) NOT NULL DEFAULT 50,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO products (id, name_en, name_mr, packet_size_grams, default_price_per_packet)
VALUES (1, 'Ready to Cook Gravy', 'तयार ओला मसाला', 100, 50)
ON CONFLICT (id) DO NOTHING;

-- 2. Customers
CREATE TABLE IF NOT EXISTS customers (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  mobile TEXT DEFAULT '',
  address TEXT DEFAULT '',
  first_purchase_date DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_customers_name_ci ON customers (LOWER(TRIM(name)));

-- 3. Production Batches
CREATE TABLE IF NOT EXISTS productions (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL DEFAULT 1 REFERENCES products(id),
  production_date DATE NOT NULL,
  quantity_kg NUMERIC(10, 3) NOT NULL CHECK (quantity_kg > 0),
  packets_produced INTEGER NOT NULL CHECK (packets_produced > 0),
  notes TEXT DEFAULT '',
  idempotency_key TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_productions_date ON productions (production_date DESC);

-- 4. Sales
CREATE TABLE IF NOT EXISTS sales (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL DEFAULT 1 REFERENCES products(id),
  customer_id BIGINT REFERENCES customers(id) ON DELETE SET NULL,
  customer_name TEXT NOT NULL,
  mobile TEXT DEFAULT '',
  sale_date DATE NOT NULL,
  packets_sold INTEGER NOT NULL CHECK (packets_sold > 0),
  quantity_kg NUMERIC(10, 3) NOT NULL CHECK (quantity_kg > 0),
  rate_per_packet NUMERIC(10, 2) NOT NULL CHECK (rate_per_packet >= 0),
  total_amount NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0),
  payment_method TEXT NOT NULL CHECK (payment_method IN ('cash', 'online')),
  payment_status TEXT NOT NULL CHECK (payment_status IN ('paid', 'partial', 'unpaid')),
  amount_received NUMERIC(12, 2) NOT NULL CHECK (amount_received >= 0),
  remaining_balance NUMERIC(12, 2) NOT NULL CHECK (remaining_balance >= 0),
  notes TEXT DEFAULT '',
  idempotency_key TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_sales_date ON sales (sale_date DESC);
CREATE INDEX IF NOT EXISTS idx_sales_customer ON sales (LOWER(customer_name));

-- 5. Stock Adjustments (Damaged, Expired, Audit Corrections)
CREATE TABLE IF NOT EXISTS stock_adjustments (
  id BIGSERIAL PRIMARY KEY,
  product_id BIGINT NOT NULL DEFAULT 1 REFERENCES products(id),
  adjustment_date DATE NOT NULL,
  adjustment_type TEXT NOT NULL CHECK (adjustment_type IN ('damaged', 'expired', 'correction_add', 'correction_sub')),
  packets_delta INTEGER NOT NULL CHECK (packets_delta <> 0),
  quantity_kg_delta NUMERIC(10, 3) NOT NULL,
  reason TEXT DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Row Level Security: Only authenticated owner can read/write business data
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE productions ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_adjustments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Owner full access products" ON products FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Owner full access customers" ON customers FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Owner full access productions" ON productions FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Owner full access sales" ON sales FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Owner full access adjustments" ON stock_adjustments FOR ALL TO authenticated USING (true) WITH CHECK (true);
