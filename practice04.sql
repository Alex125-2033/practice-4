

CREATE TABLE IF NOT EXISTS products (
    product_id     INTEGER       PRIMARY KEY,
    sku            VARCHAR(30)   UNIQUE NOT NULL,
    product_name   VARCHAR(150)  NOT NULL,
    category       VARCHAR(80),
    price          NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    stock_quantity INTEGER       NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    is_active      BOOLEAN       NOT NULL DEFAULT true,
    created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products (product_id, sku, product_name, category, price, stock_quantity, is_active)
VALUES
    (1, 'NB-001', 'Ноутбук Basic', 'Ноутбуки', 54990, 12, true),
    (2, 'MN-001', 'Монитор 27', 'Мониторы', 24990, 8, true),
    (3, 'KB-001', 'Клавиатура', 'Аксессуары', 3990, 35, true),
    (4, 'MS-001', 'Мышь', 'Аксессуары', 1990, 50, true),
    (5, 'SSD-1T', 'SSD 1 TB', 'Накопители', 8990, 18, true),
    (6, 'NB-002', 'Ноутбук Pro', 'Ноутбуки', 89990, 6, true),
    (7, 'MN-002', 'Монитор 24', 'Мониторы', 14990, 15, true),
    (8, 'SSD-512', 'SSD 512 GB', 'Накопители', 5490, 30, true),
    (9, 'HDD-2T', 'HDD 2 TB', 'Накопители', 6290, 22, true),
    (10, 'WC-001', 'Веб-камера', 'Аксессуары', 4590, 20, true),
    (11, 'PH-001', 'Смартфон Lite', 'Смартфоны', 19990, 25, true),
    (12, 'PH-002', 'Смартфон Max', 'Смартфоны', 74990, 10, true),
    (13, 'PH-003', 'Смартфон Mini', 'Смартфоны', 29990, 14, true),
    (14, 'HP-001', 'Наушники Studio', 'Аксессуары', 7990, 40, true),
    (15, 'MN-003', 'Монитор 32 4K', 'Мониторы', 39990, 5, true),
    (16, 'SSD-2T', 'SSD 2 TB', 'Накопители', 15990, 9, true),
    (17, 'NB-003', 'Ноутбук Air', 'Ноутбуки', 69990, 7, true),
    (18, 'CB-001', 'Кабель USB-C', 'Аксессуары', 590, 120, true),
    (19, 'SP-001', 'Колонки 2.0', 'Аксессуары', 2990, 28, true),
    (20, 'PH-004', 'Смартфон Pro', 'Смартфоны', 99990, 4, true),
    (21, 'NB-004', 'Ноутбук Gaming', 'Ноутбуки', 129990, 3, true),
    (22, 'TB-001', 'Планшет 10', 'Планшеты', 24990, 11, true),
    (23, 'TB-002', 'Планшет Pro', 'Планшеты', 54990, 0, true),
    (24, 'PR-001', 'Принтер лазерный', NULL, 15990, 6, true),
    (25, 'RT-001', 'Роутер Wi-Fi 6', NULL, 6990, 17, true),
    (26, 'UPS-001', 'ИБП 650VA', NULL, 5490, 9, true),
    (27, 'MS-002', 'Мышь игровая', 'Аксессуары', 3490, 0, true),
    (28, 'KB-002', 'Клавиатура механическая', 'Аксессуары', 6990, 14, false),
    (29, 'HDD-4T', 'HDD 4 TB', 'Накопители', 9990, 0, false),
    (30, 'MN-004', 'Монитор 34', 'Мониторы', 44990, 4, true)
ON CONFLICT DO NOTHING;

SELECT COUNT(*) AS products_count FROM products;



SELECT COUNT(*)                         AS total_rows,
       COUNT(category)                  AS rows_with_category,   -- NULL не считается
       SUM(stock_quantity)              AS total_units,
       SUM(price * stock_quantity)      AS stock_value,          -- стоимость остатков
       ROUND(AVG(price), 2)             AS avg_price,
       MIN(price)                       AS min_price,
       MAX(price)                       AS max_price
FROM products;


SELECT COUNT(*)                AS active_products,
       SUM(stock_quantity)     AS active_units,
       ROUND(AVG(price), 2)    AS avg_price,
       MIN(price)              AS min_price,
       MAX(price)              AS max_price
FROM products
WHERE is_active = true;



SELECT COALESCE(category, 'Без категории') AS category_name,
       COUNT(*)                             AS products_count,
       SUM(stock_quantity)                  AS units,
       ROUND(AVG(price), 2)                 AS avg_price,
       MIN(price)                           AS min_price,
       MAX(price)                           AS max_price
FROM products
WHERE is_active = true
GROUP BY category
ORDER BY products_count DESC, category_name;



SELECT COALESCE(category, 'Без категории') AS category_name,
       is_active,
       COUNT(*)                             AS products_count
FROM products
GROUP BY category, is_active
ORDER BY category_name, is_active;



SELECT category,
       COUNT(*) AS products_count
FROM products
WHERE is_active = true
GROUP BY category
HAVING COUNT(*) >= 4
ORDER BY products_count DESC, category;



SELECT category,
       COUNT(*)                AS products_count,
       SUM(stock_quantity)     AS units,
       ROUND(AVG(price), 2)    AS avg_price
FROM products
WHERE is_active = true
  AND price > 1000
GROUP BY category
HAVING COUNT(*) >= 2
   AND SUM(stock_quantity) >= 40
ORDER BY units DESC;



SELECT COUNT(*)                                   AS total,
       COUNT(*) FILTER (WHERE is_active)          AS active,
       COUNT(*) FILTER (WHERE NOT is_active)      AS inactive,
       COUNT(*) FILTER (WHERE stock_quantity = 0) AS zero_stock
FROM products;

SELECT COALESCE(category, 'Без категории')           AS category_name,
       COUNT(*)                                       AS total,
       COUNT(*) FILTER (WHERE stock_quantity = 0)     AS zero_stock,
       COUNT(*) FILTER (WHERE price > 50000)          AS expensive
FROM products
GROUP BY category
ORDER BY zero_stock DESC, category_name;



SELECT COALESCE(category, 'Без категории')                                  AS category_name,
       SUM(CASE WHEN price < 5000                    THEN 1 ELSE 0 END)     AS cheap,
       SUM(CASE WHEN price >= 5000 AND price < 30000 THEN 1 ELSE 0 END)     AS middle,
       SUM(CASE WHEN price >= 30000                  THEN 1 ELSE 0 END)     AS premium
FROM products
GROUP BY category
ORDER BY category_name;



SELECT COALESCE(category, 'Без категории') AS category_name,
       ROUND(100.0 * COUNT(*) FILTER (WHERE stock_quantity = 0)
             / NULLIF(COUNT(*), 0), 2)      AS zero_stock_pct
FROM products
GROUP BY category
ORDER BY zero_stock_pct DESC, category_name;



SELECT (SELECT COUNT(*) FROM products)                               AS total_rows,
       (SELECT SUM(n) FROM (SELECT COUNT(*) AS n
                            FROM products GROUP BY category) AS g)   AS sum_of_groups;


SELECT product_id, product_name, price, stock_quantity, is_active
FROM products
WHERE category = 'Аксессуары'
ORDER BY product_id;


SELECT COUNT(*)                AS products_count,
       SUM(stock_quantity)     AS units,
       ROUND(AVG(price), 2)    AS avg_price
FROM products
WHERE category = 'Аксессуары';


SELECT category,
       COUNT(*)                AS products_count,
       SUM(stock_quantity)     AS units,
       ROUND(AVG(price), 2)    AS avg_price
FROM products
GROUP BY category
HAVING category = 'Аксессуары';


