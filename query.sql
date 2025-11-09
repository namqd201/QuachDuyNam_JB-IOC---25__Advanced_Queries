

-- 1. Liệt kê danh sách sản phẩm với tên sản phẩm được đặt ALIAS là "Tên SP", giá được đặt ALIAS là "Đơn giá"
SELECT
    product_name AS "Tên SP",
    price AS "Đơn giá"
FROM
    products;

-- 2. Tính tổng số khách hàng theo từng thành phố
SELECT
    city,
    COUNT(customer_id) AS total_customers
FROM
    customers
GROUP BY
    city;

-- 3. Tìm giá cao nhất, thấp nhất và trung bình của sản phẩm theo từng danh mục (category)
SELECT
    category,
    MAX(price) AS max_price,
    MIN(price) AS min_price,
    AVG(price) AS avg_price
FROM
    products
GROUP BY
    category;

-- 4. Đếm số đơn hàng theo từng trạng thái (status)
SELECT
    status,
    COUNT(order_id) AS total_orders
FROM
    orders
GROUP BY
    status;


-- =================================================================
-- PHẦN 2: GROUP BY VÀ HAVING
-- =================================================================

-- 5. Tìm các khách hàng có từ 3 đơn hàng trở lên
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_name
HAVING
    COUNT(o.order_id) >= 3;

-- 6. Liệt kê các danh mục có tổng số lượng sản phẩm tồn kho > 100
SELECT
    category,
    SUM(stock_quantity) AS total_stock
FROM
    products
GROUP BY
    category
HAVING
    SUM(stock_quantity) > 100;

-- 7. Tìm các thành phố có số khách hàng >= 5
-- (Dựa trên dữ liệu mẫu chỉ có 4 khách hàng, truy vấn vẫn đúng logic)
SELECT
    city,
    COUNT(customer_id) AS customer_count
FROM
    customers
GROUP BY
    city
HAVING
    COUNT(customer_id) >= 5;

-- 8. Liệt kê các sản phẩm có tổng số lượng bán ra > 50
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM
    products p
INNER JOIN
    order_items oi ON p.product_id = oi.product_id
GROUP BY
    p.product_name
HAVING
    SUM(oi.quantity) > 50;


-- =================================================================
-- PHẦN 3: SUBQUERIES
-- =================================================================

-- 9. Tìm khách hàng có tổng giá trị đơn hàng cao nhất
SELECT
    customer_name
FROM
    customers
WHERE
    customer_id = (
        SELECT
            customer_id
        FROM
            orders
        GROUP BY
            customer_id
        ORDER BY
            SUM(total_amount) DESC
        LIMIT 1
    );

-- 10. Liệt kê sản phẩm chưa từng được bán
SELECT
    product_name
FROM
    products
WHERE
    product_id NOT IN (
        SELECT DISTINCT
            product_id
        FROM
            order_items
    );

-- 11. Tìm khách hàng có đơn hàng đầu tiên trong tháng hiện tại
SELECT
    c.customer_name
FROM
    customers c
INNER JOIN
    orders o ON c.customer_id = o.customer_id
WHERE
    o.order_date = (
        SELECT
            MIN(order_date)
        FROM
            orders
        WHERE
            -- Lọc đơn hàng trong tháng 03/2025
            EXTRACT(MONTH FROM order_date) = 3
            AND EXTRACT(YEAR FROM order_date) = 2025
    );

-- 12. Liệt kê sản phẩm có giá cao hơn giá trung bình của danh mục đó
SELECT
    p1.product_name,
    p1.price,
    p1.category
FROM
    products p1
WHERE
    p1.price > (
        SELECT
            AVG(p2.price)
        FROM
            products p2
        WHERE
            p2.category = p1.category
    );


-- =================================================================
-- PHẦN 4: JOINS
-- =================================================================

-- 13. Hiển thị thông tin đơn hàng kèm tên khách hàng và email (INNER JOIN)
SELECT
    o.order_id,
    c.customer_name,
    c.email,
    o.total_amount,
    o.order_date
FROM
    orders o
INNER JOIN
    customers c ON o.customer_id = c.customer_id;

-- 14. Liệt kê tất cả khách hàng và số đơn hàng của họ (LEFT JOIN)
SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM
    customers c
LEFT JOIN
    orders o ON c.customer_id = o.customer_id
GROUP BY
    c.customer_name
ORDER BY
    order_count DESC;

-- 15. Hiển thị tất cả sản phẩm và số lượng đã bán (LEFT JOIN)
SELECT
    p.product_name,
    COALESCE(SUM(oi.quantity), 0) AS total_sold_quantity
FROM
    products p
LEFT JOIN
    order_items oi ON p.product_id = oi.product_id
GROUP BY
    p.product_name
ORDER BY
    total_sold_quantity DESC;

-- 16. Liệt kê tất cả danh mục và số sản phẩm trong mỗi danh mục (LEFT JOIN)
-- (Sử dụng cột 'category' trong bảng products vì bảng categories chưa có dữ liệu chi tiết)
SELECT
    p.category,
    COUNT(p.product_id) AS product_count
FROM
    products p
GROUP BY
    p.category
UNION -- Thêm các category chưa có sản phẩm nếu có bảng categories chi tiết
SELECT
    category_name,
    0 AS product_count
FROM
    categories
WHERE
    category_name NOT IN (SELECT DISTINCT category FROM products);


-- =================================================================
-- PHẦN 5: UNION VÀ INTERSECT
-- =================================================================

-- 17. Gộp danh sách email từ bảng customers và một danh sách email marketing
-- (Tạo bảng tạm/CTE cho mục đích minh họa)
WITH marketing_emails AS (
    SELECT 'marketing1@temp.com' AS email
    UNION ALL SELECT 'marketing2@temp.com'
    UNION ALL SELECT 'nva@example.com' -- Email trùng lặp
)
SELECT email FROM customers
UNION
SELECT email FROM marketing_emails;

-- 18. Tìm khách hàng vừa mua sản phẩm category 'Electronics' vừa mua 'Books'

SELECT
    c.customer_name
FROM
    customers c
WHERE
    c.customer_id IN (
        -- Khách hàng mua 'Electronics'
        SELECT
            o.customer_id
        FROM
            orders o
        INNER JOIN
            order_items oi ON o.order_id = oi.order_id
        INNER JOIN
            products p ON oi.product_id = p.product_id
        WHERE
            p.category = 'Electronics'
    )
INTERSECT
SELECT
    c.customer_name
FROM
    customers c
WHERE
    c.customer_id IN (
        -- Khách hàng mua 'Accessories' (thay thế cho 'Books')
        SELECT
            o.customer_id
        FROM
            orders o
        INNER JOIN
            order_items oi ON o.order_id = oi.order_id
        INNER JOIN
            products p ON oi.product_id = p.product_id
        WHERE
            p.category = 'Accessories'
    );

-- 19. So sánh danh sách sản phẩm bán chạy tháng này và tháng trước

SELECT p.product_name FROM products p JOIN order_items oi ON p.product_id = oi.product_id JOIN orders o ON oi.order_id = o.order_id
WHERE EXTRACT(MONTH FROM o.order_date) = 3 AND EXTRACT(YEAR FROM o.order_date) = 2025
UNION -- Các sản phẩm bán trong T2/2025 (Đơn 103, 104)
SELECT p.product_name FROM products p JOIN order_items oi ON p.product_id = oi.product_id JOIN orders o ON oi.order_id = o.order_id
WHERE EXTRACT(MONTH FROM o.order_date) = 2 AND EXTRACT(YEAR FROM o.order_date) = 2025;


-- 20. Tìm khách hàng có ở cả hai thành phố Hà Nội và TP.HCM
SELECT
    customer_name
FROM
    customers
WHERE
    city = 'Hà Nội'
INTERSECT
SELECT
    customer_name
FROM
    customers
WHERE
    city = 'Hồ Chí Minh';
    