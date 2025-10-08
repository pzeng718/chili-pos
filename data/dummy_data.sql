-- CHILI POS Dummy Data

-- Insert categories
INSERT INTO categories (name, description, sort_order) VALUES
('All', 'All menu items', 0),
('Breakfast', 'Breakfast items', 1),
('Soups', 'Soup varieties', 2),
('Pasta', 'Pasta dishes', 3),
('Main Course', 'Main course dishes', 4),
('Burgers', 'Burger varieties', 5);

-- Get category IDs for reference
DO $$
DECLARE
    breakfast_id UUID;
    soups_id UUID;
    pasta_id UUID;
    main_course_id UUID;
    burgers_id UUID;
BEGIN
    SELECT id INTO breakfast_id FROM categories WHERE name = 'Breakfast';
    SELECT id INTO soups_id FROM categories WHERE name = 'Soups';
    SELECT id INTO pasta_id FROM categories WHERE name = 'Pasta';
    SELECT id INTO main_course_id FROM categories WHERE name = 'Main Course';
    SELECT id INTO burgers_id FROM categories WHERE name = 'Burgers';

    -- Insert menu items
    INSERT INTO menu_items (name, description, price, is_vegetarian, category_id, preparation_time, calories, allergens) VALUES
    -- Breakfast items
    ('Classic Pancakes', 'Fluffy pancakes served with maple syrup and butter', 12.99, true, breakfast_id, 15, 450, ARRAY['gluten', 'dairy', 'eggs']),
    ('Avocado Toast', 'Smashed avocado on sourdough with poached eggs', 14.50, true, breakfast_id, 12, 320, ARRAY['gluten', 'eggs']),
    ('Breakfast Burrito', 'Scrambled eggs, cheese, and vegetables wrapped in a tortilla', 13.75, true, breakfast_id, 18, 380, ARRAY['gluten', 'dairy', 'eggs']),
    ('French Toast', 'Thick sliced bread dipped in egg batter and fried golden', 11.99, true, breakfast_id, 14, 420, ARRAY['gluten', 'dairy', 'eggs']),
    ('Granola Bowl', 'Greek yogurt with fresh berries and house-made granola', 9.99, true, breakfast_id, 5, 280, ARRAY['dairy', 'nuts']),

    -- Soups
    ('Tomato Basil Soup', 'Creamy tomato soup with fresh basil and croutons', 8.99, true, soups_id, 12, 180, ARRAY['dairy']),
    ('Chicken Noodle Soup', 'Homemade chicken broth with vegetables and egg noodles', 9.99, false, soups_id, 15, 220, ARRAY['gluten', 'eggs']),
    ('Mushroom Soup', 'Rich and creamy mushroom soup with truffle oil', 10.50, true, soups_id, 18, 190, ARRAY['dairy']),
    ('Thai Coconut Soup', 'Spicy coconut soup with lemongrass and vegetables', 11.99, true, soups_id, 20, 160, ARRAY['coconut']),

    -- Pasta
    ('Spaghetti Carbonara', 'Classic Italian pasta with eggs, cheese, and pancetta', 18.99, false, pasta_id, 20, 650, ARRAY['gluten', 'dairy', 'eggs']),
    ('Penne Arrabbiata', 'Spicy tomato sauce with penne pasta and fresh herbs', 16.50, true, pasta_id, 15, 480, ARRAY['gluten']),
    ('Fettuccine Alfredo', 'Creamy parmesan sauce with fettuccine', 17.99, true, pasta_id, 18, 720, ARRAY['gluten', 'dairy']),
    ('Lasagna', 'Layered pasta with meat sauce and cheese', 19.99, false, pasta_id, 25, 580, ARRAY['gluten', 'dairy', 'eggs']),

    -- Main Course
    ('Grilled Salmon', 'Atlantic salmon with lemon herb butter', 24.99, false, main_course_id, 22, 420, ARRAY['fish']),
    ('Ribeye Steak', '12oz prime ribeye with garlic mashed potatoes', 32.99, false, main_course_id, 25, 680, ARRAY[]),
    ('Chicken Parmesan', 'Breaded chicken breast with marinara and mozzarella', 21.99, false, main_course_id, 20, 550, ARRAY['gluten', 'dairy', 'eggs']),
    ('Vegetable Stir Fry', 'Mixed vegetables stir-fried with tofu and rice', 18.50, true, main_course_id, 15, 320, ARRAY['soy']),
    ('Tasty Vegetable Salad Healthy Diet', 'Mixed greens with vegetables, nuts, and vinaigrette', 17.99, true, main_course_id, 10, 180, ARRAY['nuts']),

    -- Burgers
    ('Original Chess Meat Burger With Chips', 'Beef patty with cheese, lettuce, tomato, and chips', 23.99, false, burgers_id, 18, 650, ARRAY['gluten', 'dairy']),
    ('Classic Cheeseburger', 'Beef patty with cheese, lettuce, tomato, and pickles', 16.99, false, burgers_id, 15, 480, ARRAY['gluten', 'dairy']),
    ('Veggie Burger', 'Plant-based patty with avocado and special sauce', 15.50, true, burgers_id, 12, 380, ARRAY['gluten']),
    ('Bacon Burger', 'Beef patty with crispy bacon and BBQ sauce', 18.99, false, burgers_id, 16, 520, ARRAY['gluten', 'dairy']),
    ('Original Chess Burger With French Fries', 'Cheeseburger with French fries', 10.59, true, burgers_id, 14, 420, ARRAY['gluten', 'dairy']),
    ('Fresh Orange Juice With Basil Seed No Sugar (Veg)', 'Refreshing orange juice with basil seeds', 12.99, true, main_course_id, 5, 120, ARRAY[]),
    ('Meat Sushi Maki With Tuna, Ship And Other (Non Veg)', 'Assorted sushi rolls with tuna and seafood', 9.99, false, main_course_id, 12, 280, ARRAY['fish', 'shellfish']),
    ('Tacos Salsa With Chickens Grilled', 'Grilled chicken tacos with salsa', 14.99, false, main_course_id, 16, 380, ARRAY['gluten']);

END $$;

-- Insert tables
INSERT INTO tables (table_number, capacity, status, location) VALUES
('1', 2, 'available', 'Window'),
('2', 4, 'available', 'Main Hall'),
('3', 6, 'available', 'Main Hall'),
('4', 4, 'occupied', 'Main Hall'),
('5', 2, 'available', 'Terrace'),
('6', 8, 'reserved', 'Private Room'),
('7', 4, 'available', 'Terrace'),
('8', 2, 'available', 'Window');

-- Insert a sample order for Table 4 (matching the image)
DO $$
DECLARE
    table4_id UUID;
    order_id UUID;
    veg_salad_id UUID;
    sushi_id UUID;
    tacos_id UUID;
BEGIN
    SELECT id INTO table4_id FROM tables WHERE table_number = '4';
    SELECT id INTO order_id FROM orders WHERE table_id = table4_id LIMIT 1;

    -- If no order exists, create one
    IF order_id IS NULL THEN
        INSERT INTO orders (table_id, customer_name, order_type, status, total_amount, tax_amount)
        VALUES (table4_id, 'Floyd Miles', 'dine_in', 'preparing', 65.06, 3.10)
        RETURNING id INTO order_id;
    END IF;

    -- Get menu item IDs
    SELECT id INTO veg_salad_id FROM menu_items WHERE name = 'Tasty Vegetable Salad Healthy Diet' LIMIT 1;
    SELECT id INTO sushi_id FROM menu_items WHERE name = 'Meat Sushi Maki With Tuna, Ship And Other' LIMIT 1;
    SELECT id INTO tacos_id FROM menu_items WHERE name = 'Tacos Salsa With Chickens Grilled' LIMIT 1;

    -- Insert order items if they don't exist
    IF veg_salad_id IS NOT NULL THEN
        INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
        VALUES (order_id, veg_salad_id, 1, 12.99, 12.99)
        ON CONFLICT (order_id, menu_item_id, notes) DO NOTHING;
    END IF;

    IF sushi_id IS NOT NULL THEN
        INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
        VALUES (order_id, sushi_id, 1, 9.99, 9.99)
        ON CONFLICT (order_id, menu_item_id, notes) DO NOTHING;
    END IF;

    IF tacos_id IS NOT NULL THEN
        INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
        VALUES (order_id, tacos_id, 1, 14.99, 14.99)
        ON CONFLICT (order_id, menu_item_id, notes) DO NOTHING;
    END IF;

END $$;

-- Insert additional sample orders for the status display
DO $$
DECLARE
    table1_id UUID;
    table2_id UUID;
    table3_id UUID;
BEGIN
    SELECT id INTO table1_id FROM tables WHERE table_number = '1';
    SELECT id INTO table2_id FROM tables WHERE table_number = '2';
    SELECT id INTO table3_id FROM tables WHERE table_number = '3';

    -- Order for Table 1
    INSERT INTO orders (table_id, customer_name, order_type, status, total_amount, tax_amount)
    VALUES (table1_id, 'John Doe', 'dine_in', 'preparing', 45.50, 2.28)
    ON CONFLICT DO NOTHING;

    -- Order for Table 2
    INSERT INTO orders (table_id, customer_name, order_type, status, total_amount, tax_amount)
    VALUES (table2_id, 'Jane Smith', 'dine_in', 'preparing', 32.75, 1.64)
    ON CONFLICT DO NOTHING;

    -- Order for Table 3
    INSERT INTO orders (table_id, customer_name, order_type, status, total_amount, tax_amount)
    VALUES (table3_id, 'Bob Johnson', 'dine_in', 'ready', 28.99, 1.45)
    ON CONFLICT DO NOTHING;

END $$;

-- Insert sample order items for additional tables (simplified)
INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
SELECT
    o.id,
    m.id,
    2,
    m.price,
    m.price * 2
FROM orders o
JOIN menu_items m ON m.name IN ('Classic Pancakes', 'Avocado Toast')
WHERE o.customer_name = 'John Doe'
LIMIT 2;

INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
SELECT
    o.id,
    m.id,
    1,
    m.price,
    m.price
FROM orders o
JOIN menu_items m ON m.name IN ('Spaghetti Carbonara', 'Tomato Basil Soup')
WHERE o.customer_name = 'Jane Smith'
LIMIT 2;

INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price)
SELECT
    o.id,
    m.id,
    1,
    m.price,
    m.price
FROM orders o
JOIN menu_items m ON m.name IN ('Grilled Salmon', 'Classic Cheeseburger')
WHERE o.customer_name = 'Bob Johnson'
LIMIT 2;
