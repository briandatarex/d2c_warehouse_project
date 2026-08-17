```sql
/*
    Gold Layer

    Purpose:
        Create the final business-oriented views used for analysis.

    Process:
        1. Build the product dimension from catalogue and cart data.
        2. Build the user dimension with relevant customer attributes.
        3. Build the cart dimension with gross, discount, and net values.
        4. Build the cart item fact table with transaction-level metrics.

    Important:
        The Gold layer uses views rather than physical tables.
        Therefore, the timings below measure view-definition creation,
        not the execution time of the underlying queries.

    Technology:
        SQL - Transformation and business modelling
*/

CREATE OR REPLACE PROCEDURE load_gold_layer()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time   TIMESTAMP;
BEGIN

    RAISE NOTICE '========================================';
    RAISE NOTICE 'Starting Gold Layer';
    RAISE NOTICE '========================================';


    -- =====================================================
    -- Create Product Dimension
    -- =====================================================

    start_time := clock_timestamp();

    CREATE OR REPLACE VIEW gold.dim_products AS

    WITH cart_products AS (
        SELECT DISTINCT
            product_id,
            product_name,
            thumbnail
        FROM silver.cart_products
    ),

    catalogue_products AS (
        SELECT
            product_id,
            title AS product_name,
            brand,
            category,
            sku,
            price AS catalogue_price,
            stock
        FROM silver.products
    )

    SELECT
        p.product_id,
        p.product_name,
        p.brand,
        p.category,
        p.sku,
        p.catalogue_price,
        p.stock
    FROM catalogue_products p

    UNION ALL

    SELECT
        cp.product_id,
        cp.product_name,
        NULL::TEXT AS brand,
        NULL::TEXT AS category,
        NULL::TEXT AS sku,
        NULL::NUMERIC AS catalogue_price,
        NULL::INTEGER AS stock
    FROM cart_products cp
    WHERE NOT EXISTS (
        SELECT 1
        FROM catalogue_products p
        WHERE p.product_id = cp.product_id
    );

    end_time := clock_timestamp();

    RAISE NOTICE 'dim_products created. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Create User Dimension
    -- =====================================================

    start_time := clock_timestamp();

    CREATE OR REPLACE VIEW gold.dim_users AS

    SELECT
        user_id,
        CONCAT(first_name, ' ', last_name) AS full_name,
        age,
        CASE
            WHEN UPPER(gender) = 'MALE' THEN 'Male'
            WHEN UPPER(gender) = 'FEMALE' THEN 'Female'
            ELSE 'Other'
        END AS gender,
        university
    FROM silver.users;

    end_time := clock_timestamp();

    RAISE NOTICE 'dim_users created. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Create Cart Dimension
    -- =====================================================

    start_time := clock_timestamp();

    CREATE OR REPLACE VIEW gold.dim_carts AS

    SELECT
        cart_id,
        user_id,
        total_products,
        total_quantity,
        total AS gross_total,
        total - discounted_total AS discount_amount,
        discounted_total AS net_total
    FROM silver.carts;

    end_time := clock_timestamp();

    RAISE NOTICE 'dim_carts created. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Create Cart Item Fact
    -- =====================================================

    start_time := clock_timestamp();

    CREATE OR REPLACE VIEW gold.fact_cart_items AS

    SELECT
        ci.cart_id,
        c.user_id,
        ci.product_id,
        ci.quantity,

        -- Transaction-level price derived from cart JSON
        ci.price AS unit_price,

        ci.total AS gross_total,

        ci.discount_percentage,

        ci.total - ci.discounted_total AS discount_amount,

        ci.discounted_total AS net_total

    FROM silver.cart_items ci

    JOIN silver.carts c
        ON ci.cart_id = c.cart_id;

    end_time := clock_timestamp();

    RAISE NOTICE 'fact_cart_items created. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Completion
    -- =====================================================

    RAISE NOTICE '========================================';
    RAISE NOTICE 'Gold Layer Completed';
    RAISE NOTICE '========================================';

END;
$$;


-- Execute Gold Layer
CALL load_gold_layer();
```
