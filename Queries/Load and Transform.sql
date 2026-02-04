use pizza_sales;

desc orders;

alter table orders
modify date DATE,
modify time TIME;

select * from orders limit 200;

ALTER TABLE pizzas
MODIFY pizza_id VARCHAR(50),
MODIFY pizza_type_id VARCHAR(50);

ALTER TABLE order_details
MODIFY pizza_id VARCHAR(50);

ALTER TABLE pizza_types
MODIFY pizza_type_id VARCHAR(50);

desc pizzas;
desc order_details;
desc pizza_types;





alter table orders
ADD primary key (order_id);

alter table pizzas
add primary key (pizza_id);

alter table pizza_types
add primary key (pizza_type_id);

alter table order_details
ADD primary key (order_details_id),
ADD foreign key (order_id) references orders(order_id),
ADD FOREIGN KEY (pizza_id) REFERENCES pizzas(pizza_id);

alter table pizzas
add foreign key (pizza_type_id) references pizza_types(pizza_type_id);


desc pizzas;
desc order_details;
desc pizza_types;
desc orders;


CREATE VIEW pizza_sales_clean AS
SELECT
    o.order_id,
    o.date,
    o.time,
    od.quantity,
    p.pizza_id,
    pt.name AS pizza_name,
    pt.category,
    p.size,
    p.price,
    (od.quantity * p.price) AS total_price
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id;

