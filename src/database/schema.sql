-- ============================================================
--  SCHEMA - Tienda física + online con múltiples sucursales
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;
SET NAMES utf8mb4;

-- ─── ROLES ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS roles (
  id         TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(50) NOT NULL UNIQUE,
  -- valores: 'admin', 'branch_manager', 'employee'
  created_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO roles (name) VALUES ('admin'), ('branch_manager'), ('employee');

-- ─── SUCURSALES ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS branches (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  address    VARCHAR(255),
  phone      VARCHAR(30),
  is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ─── USUARIOS (admin / branch_manager / employee) ─────────
CREATE TABLE IF NOT EXISTS users (
  id         INT UNSIGNED     AUTO_INCREMENT PRIMARY KEY,
  branch_id  INT UNSIGNED,
  -- NULL solo si role = admin
  -- branch_manager y employee SIEMPRE requieren branch_id (validar en backend)
  role_id    TINYINT UNSIGNED NOT NULL,
  name       VARCHAR(100)     NOT NULL,
  email      VARCHAR(150)     NOT NULL UNIQUE,
  password   VARCHAR(255)     NOT NULL,             -- bcrypt
  is_active  BOOLEAN          NOT NULL DEFAULT TRUE,
  created_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL,
  CONSTRAINT fk_users_role   FOREIGN KEY (role_id)   REFERENCES roles(id)
) ENGINE=InnoDB;

-- ─── CLIENTES (web de ventas) ─────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,
  phone      VARCHAR(30),
  address    VARCHAR(255),
  is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ─── CATEGORÍAS ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  is_active   BOOLEAN      NOT NULL DEFAULT TRUE,
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ─── PRODUCTOS ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
  id          INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  category_id INT UNSIGNED,
  name        VARCHAR(150)  NOT NULL,
  description TEXT,
  price       DECIMAL(10,2) NOT NULL,
  cost        DECIMAL(10,2),
  sku         VARCHAR(100)  UNIQUE,
  image_url   VARCHAR(500),
  is_active   BOOLEAN       NOT NULL DEFAULT TRUE,
  created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── STOCK POR SUCURSAL ───────────────────────────────────
CREATE TABLE IF NOT EXISTS inventory (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id INT UNSIGNED NOT NULL,
  branch_id  INT UNSIGNED NOT NULL,
  quantity   INT          NOT NULL DEFAULT 0,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_inventory (product_id, branch_id),
  CONSTRAINT fk_inventory_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_inventory_branch  FOREIGN KEY (branch_id)  REFERENCES branches(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── MOVIMIENTOS DE STOCK ────────────────────────────────
CREATE TABLE IF NOT EXISTS stock_movements (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id INT UNSIGNED NOT NULL,
  branch_id  INT UNSIGNED NOT NULL,
  user_id    INT UNSIGNED,
  type       ENUM('in','out','adjustment','transfer') NOT NULL,
  quantity   INT          NOT NULL,
  reason     VARCHAR(255),
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_stockmov_product FOREIGN KEY (product_id) REFERENCES products(id),
  CONSTRAINT fk_stockmov_branch  FOREIGN KEY (branch_id)  REFERENCES branches(id),
  CONSTRAINT fk_stockmov_user    FOREIGN KEY (user_id)    REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── OFERTAS ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS offers (
  id             INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  product_id     INT UNSIGNED  NOT NULL,
  discount_type  ENUM('percentage','fixed') NOT NULL,
  discount_value DECIMAL(10,2) NOT NULL,
  starts_at      DATETIME      NOT NULL,
  ends_at        DATETIME      NOT NULL,
  is_active      BOOLEAN       NOT NULL DEFAULT TRUE,
  created_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_offers_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── PEDIDOS ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  customer_id    INT UNSIGNED,                      -- NULL = consumidor final anónimo
  branch_id      INT UNSIGNED NOT NULL,
  user_id        INT UNSIGNED,                      -- empleado que registró la venta
  type           ENUM('online','in_store') NOT NULL,
  status         ENUM('pending','confirmed','processing','shipped','delivered','cancelled') NOT NULL DEFAULT 'pending',
  total          DECIMAL(10,2) NOT NULL,
  invoice_number VARCHAR(50)   UNIQUE,              -- número de comprobante generado
  notes          TEXT,
  created_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  CONSTRAINT fk_orders_branch   FOREIGN KEY (branch_id)   REFERENCES branches(id),
  CONSTRAINT fk_orders_user     FOREIGN KEY (user_id)     REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── LÍNEAS DE PEDIDO ────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  id         INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  order_id   INT UNSIGNED  NOT NULL,
  product_id INT UNSIGNED  NOT NULL,
  quantity   INT           NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  subtotal   DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_orderitems_order   FOREIGN KEY (order_id)   REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_orderitems_product FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;

-- ─── PAGOS ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS payments (
  id              INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  order_id        INT UNSIGNED  NOT NULL UNIQUE,
  method          ENUM('cash','card','transfer','mercadopago','other') NOT NULL,
  status          ENUM('pending','completed','failed','refunded') NOT NULL DEFAULT 'pending',
  amount          DECIMAL(10,2) NOT NULL,
  transaction_ref VARCHAR(255),
  paid_at         DATETIME,
  created_at      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── FACTURAS / COMPROBANTES ──────────────────────────────
-- Guarda los datos completos del comprobante + ruta del PDF generado
CREATE TABLE IF NOT EXISTS invoices (
  id                INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  order_id          INT UNSIGNED  NOT NULL UNIQUE,
  invoice_number    VARCHAR(50)   NOT NULL UNIQUE,
  -- Datos del emisor (snapshot al momento de emisión)
  branch_name       VARCHAR(100)  NOT NULL,
  branch_address    VARCHAR(255),
  -- Datos del receptor (snapshot al momento de emisión)
  customer_name     VARCHAR(150)  NOT NULL DEFAULT 'Consumidor Final',
  customer_email    VARCHAR(150),
  customer_phone    VARCHAR(30),
  customer_address  VARCHAR(255),
  -- Totales
  subtotal          DECIMAL(10,2) NOT NULL,
  discount_total    DECIMAL(10,2) NOT NULL DEFAULT 0,
  total             DECIMAL(10,2) NOT NULL,
  payment_method    ENUM('cash','card','transfer','mercadopago','other') NOT NULL,
  -- PDF
  pdf_path          VARCHAR(500),                   -- ruta del archivo en el servidor
  -- Metadata
  issued_by         INT UNSIGNED,                   -- usuario que emitió
  issued_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_invoices_order FOREIGN KEY (order_id)   REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_invoices_user  FOREIGN KEY (issued_by)  REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── ITEMS DE LA FACTURA (snapshot) ──────────────────────
-- Snapshot de los productos al momento de facturar (precio puede cambiar después)
CREATE TABLE IF NOT EXISTS invoice_items (
  id             INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  invoice_id     INT UNSIGNED  NOT NULL,
  product_name   VARCHAR(150)  NOT NULL,            -- snapshot del nombre
  product_sku    VARCHAR(100),                      -- snapshot del SKU
  quantity       INT           NOT NULL,
  unit_price     DECIMAL(10,2) NOT NULL,            -- snapshot del precio
  discount       DECIMAL(10,2) NOT NULL DEFAULT 0,
  subtotal       DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_invoiceitems_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── TRANSACCIONES FINANCIERAS ────────────────────────────
CREATE TABLE IF NOT EXISTS transactions (
  id          INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  branch_id   INT UNSIGNED,
  user_id     INT UNSIGNED,
  type        ENUM('income','expense') NOT NULL,
  category    VARCHAR(100),
  amount      DECIMAL(10,2) NOT NULL,
  description VARCHAR(255),
  date        DATE          NOT NULL,
  created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_transactions_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL,
  CONSTRAINT fk_transactions_user   FOREIGN KEY (user_id)   REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── INVERSIONES ─────────────────────────────────────────
-- Solo admin y branch_manager pueden cargarlas (validar en backend)
CREATE TABLE IF NOT EXISTS investments (
  id          INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  branch_id   INT UNSIGNED,
  user_id     INT UNSIGNED,
  name        VARCHAR(150)  NOT NULL,
  amount      DECIMAL(10,2) NOT NULL,
  description TEXT,
  date        DATE          NOT NULL,
  created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_investments_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL,
  CONSTRAINT fk_investments_user   FOREIGN KEY (user_id)   REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── PIN DE CIERRE DE CAJA POR SUCURSAL ──────────────────
CREATE TABLE IF NOT EXISTS cash_register_pins (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id  INT UNSIGNED NOT NULL UNIQUE,
  pin        VARCHAR(255) NOT NULL,                 -- bcrypt
  updated_by INT UNSIGNED,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_crpin_branch FOREIGN KEY (branch_id)  REFERENCES branches(id) ON DELETE CASCADE,
  CONSTRAINT fk_crpin_user   FOREIGN KEY (updated_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── CIERRE DE CAJA ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS cash_register_closes (
  id               INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  branch_id        INT UNSIGNED  NOT NULL,
  closed_by        INT UNSIGNED,
  date             DATE          NOT NULL,
  total_sales      DECIMAL(10,2) NOT NULL DEFAULT 0,
  total_orders     INT           NOT NULL DEFAULT 0,
  total_expenses   DECIMAL(10,2) NOT NULL DEFAULT 0,
  expected_cash    DECIMAL(10,2) NOT NULL DEFAULT 0,
  counted_cash     DECIMAL(10,2) NOT NULL DEFAULT 0,
  cash_difference  DECIMAL(10,2) NOT NULL DEFAULT 0,
  net_total        DECIMAL(10,2) NOT NULL DEFAULT 0,
  notes            TEXT,
  created_at       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_close_per_day (branch_id, date),
  CONSTRAINT fk_crc_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE CASCADE,
  CONSTRAINT fk_crc_user   FOREIGN KEY (closed_by) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── DESGLOSE POR MÉTODO DE PAGO DEL CIERRE ──────────────
CREATE TABLE IF NOT EXISTS cash_close_payment_breakdown (
  id            INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
  cash_close_id INT UNSIGNED  NOT NULL,
  method        ENUM('cash','card','transfer','mercadopago','other') NOT NULL,
  amount        DECIMAL(10,2) NOT NULL DEFAULT 0,
  UNIQUE KEY uq_breakdown (cash_close_id, method),
  CONSTRAINT fk_breakdown_close FOREIGN KEY (cash_close_id) REFERENCES cash_register_closes(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ─── LOG DE ACCIONES DEL SISTEMA ──────────────────────────
-- Registra quién hizo qué y cuándo en todo el sistema
CREATE TABLE IF NOT EXISTS activity_logs (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id     INT UNSIGNED,                         -- NULL si fue acción del sistema
  branch_id   INT UNSIGNED,
  action      VARCHAR(100) NOT NULL,
  -- ejemplos: 'sale.created', 'stock.updated', 'invoice.generated',
  --           'cash.closed', 'product.created', 'user.login'
  entity      VARCHAR(50),                          -- tabla afectada: 'orders', 'products', etc.
  entity_id   INT UNSIGNED,                         -- ID del registro afectado
  detail      JSON,                                 -- datos extra (valores anteriores/nuevos)
  ip_address  VARCHAR(45),
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_logs_user   FOREIGN KEY (user_id)   REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_logs_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- ─── CONFIGURACIÓN DEL SITIO ──────────────────────────────
CREATE TABLE IF NOT EXISTS site_settings (
  id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id       INT UNSIGNED UNIQUE,
  primary_color   VARCHAR(7)   NOT NULL DEFAULT '#3B82F6',
  secondary_color VARCHAR(7)   NOT NULL DEFAULT '#1E40AF',
  accent_color    VARCHAR(7)   NOT NULL DEFAULT '#F59E0B',
  font_family     VARCHAR(100) DEFAULT 'Inter',
  store_name      VARCHAR(150),
  logo_url        VARCHAR(500),
  updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_sitesettings_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO site_settings (branch_id) VALUES (NULL);

-- ─── HERO BANNERS / FLYERS ────────────────────────────────
CREATE TABLE IF NOT EXISTS hero_banners (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  branch_id  INT UNSIGNED,
  title      VARCHAR(150),
  image_url  VARCHAR(500) NOT NULL,
  link_url   VARCHAR(500),
  is_active  BOOLEAN      NOT NULL DEFAULT TRUE,
  sort_order TINYINT      NOT NULL DEFAULT 0,
  starts_at  DATETIME,
  ends_at    DATETIME,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_herobanners_branch FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE CASCADE
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;