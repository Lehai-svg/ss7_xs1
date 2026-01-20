-- tao bang customers
create table customers (
    customer_id serial primary key,
    full_name varchar(100),
    email varchar(100) unique,
    city varchar(50)
);

-- tao bang products
create table products (
    product_id serial primary key,
    product_name varchar(100),
    category text[],
    price numeric(10,2)
);

-- tao bang orders
create table orders (
    order_id serial primary key,
    customer_id int references customers(customer_id),
    product_id int references products(product_id),
    order_date date,
    quantity int
);

-- them du lieu mau cho customers (5)
insert into customers (full_name, email, city) values
('nguyen van an', 'an@gmail.com', 'ha noi'),
('tran thi binh', 'binh@gmail.com', 'ho chi minh'),
('le van cuong', 'cuong@gmail.com', 'da nang'),
('pham thi dao', 'dao@gmail.com', 'ha noi'),
('hoang van em', 'em@gmail.com', 'can tho');

-- them du lieu mau cho products (5)
insert into products (product_name, category, price) values
('iphone 14', array['electronics','mobile'], 900),
('samsung tv', array['electronics','tv'], 1200),
('laptop dell', array['electronics','computer'], 800),
('ban phim co', array['accessories','computer'], 150),
('tai nghe bluetooth', array['electronics','audio'], 200);

-- them du lieu mau cho orders (10)
insert into orders (customer_id, product_id, order_date, quantity) values
(1,1,'2024-01-05',1),
(1,3,'2024-02-10',2),
(2,2,'2024-02-12',1),
(3,3,'2024-02-20',1),
(4,4,'2024-03-01',3),
(5,5,'2024-03-05',2),
(2,1,'2024-03-10',1),
(3,2,'2024-03-15',1),
(4,3,'2024-03-20',2),
(1,5,'2024-03-25',1);

-- 2a. tao chi muc btree cho email
create index idx_customers_email
on customers (email);

-- 2b. tao hash index cho city
create index idx_customers_city_hash
on customers using hash (city);

-- 2c. tao gin index cho category (mang)
create index idx_products_category_gin
on products using gin (category);

-- 2d. tao gist index cho price (ho tro khoang gia)
create extension if not exists btree_gist;

create index idx_products_price_gist
on products using gist (price);

-- 3a. tim khach hang theo email (truoc/sau index)
explain analyze
select *
from customers
where email = 'an@gmail.com';

-- 3b. tim san pham co category chua electronics
explain analyze
select *
from products
where category @> array['electronics'];

-- 3c. tim san pham trong khoang gia 500 den 1000
explain analyze
select *
from products
where price between 500 and 1000;

-- 4. clustered index tren orders theo order_date
create index idx_orders_order_date
on orders (order_date);

cluster orders using idx_orders_order_date;

-- 5a. view xem top 3 khach hang mua nhieu nhat
create or replace view v_top_customers as
select
    c.customer_id,
    c.full_name,
    sum(o.quantity) as total_quantity
from orders o
join customers c on o.customer_id = c.customer_id
group by c.customer_id, c.full_name
order by total_quantity desc
limit 3;

select * from v_top_customers;

-- 5b. view xem tong doanh thu theo tung san pham
create or replace view v_product_revenue as
select
    p.product_id,
    p.product_name,
    sum(o.quantity * p.price) as total_revenue
from orders o
join products p on o.product_id = p.product_id
group by p.product_id, p.product_name;

select * from v_product_revenue;

-- 6a. tao view cho phep chinh sua city cua khach hang
create or replace view v_customer_city as
select
    customer_id,
    full_name,
    city
from customers
with check option;

-- 6b. cap nhat city qua view va kiem tra bang goc
update v_customer_city
set city = 'hai phong'
where customer_id = 1;

select *
from customers
where customer_id = 1;
