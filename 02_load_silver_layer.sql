/*
    Silver Layer Load Procedure

    Purpose:
    Loads and transforms data from the Bronze layer into the Silver layer.

    Process:
    1. Truncate existing Silver tables.
    2. Extract and transform JSON data from Bronze.
    3. Insert the transformed data into Silver.
    4. Track and report the load time for each table.

    Source: Bronze layer
    Target: Silver layer
    Transformation: SQL / JSONB
*/

CREATE OR REPLACE PROCEDURE load_silver_layer()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time   TIMESTAMP;
BEGIN

    RAISE NOTICE '========================================';
    RAISE NOTICE 'Starting Silver Layer Load';
    RAISE NOTICE '========================================';


    -- =====================================================
    -- Load Users
    -- =====================================================

    start_time := clock_timestamp();

    TRUNCATE TABLE silver.users;

    INSERT INTO silver.users (
        user_id,
        first_name,
        last_name,
        maiden_name,
        age,
        gender,
        email,
        phone,
        username,
        birth_date,
        blood_group,
        height,
        weight,
        eye_color,
        hair_color,
        hair_type,
        ip_address,
        university,
        ein,
        ssn,
        role,
        load_timestamp
    )
    SELECT
        (payload->>'id')::INT,
        payload->>'firstName',
        payload->>'lastName',
        payload->>'maidenName',
        (payload->>'age')::INT,
        payload->>'gender',
        payload->>'email',
        payload->>'phone',
        payload->>'username',
        (payload->>'birthDate')::DATE,
        payload->>'bloodGroup',
        (payload->>'height')::DECIMAL(5,2),
        (payload->>'weight')::DECIMAL(5,2),
        payload->>'eyeColor',
        payload->'hair'->>'color',
        payload->'hair'->>'type',
        payload->>'ip',
        payload->>'university',
        payload->>'ein',
        payload->>'ssn',
        payload->>'role',
        load_timestamp
    FROM bronze.raw_users;

    end_time := clock_timestamp();

    RAISE NOTICE 'Users loaded successfully. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Load Products
    -- =====================================================

    start_time := clock_timestamp();

    TRUNCATE TABLE silver.products;

    INSERT INTO silver.products
    SELECT
        (payload->>'id')::INT,
        payload->>'title',
        payload->>'description',
        payload->>'category',
        payload->>'brand',
        payload->>'sku',
        (payload->>'price')::NUMERIC(10,2),
        (payload->>'discountPercentage')::NUMERIC(5,2),
        (payload->>'rating')::NUMERIC(3,2),
        (payload->>'stock')::INT,
        (payload->>'minimumOrderQuantity')::INT,
        (payload->>'weight')::NUMERIC(6,2),
        payload->>'warrantyInformation',
        payload->>'shippingInformation',
        payload->>'availabilityStatus',
        payload->>'returnPolicy',
        payload->>'thumbnail',
        load_timestamp
    FROM bronze.raw_products;

    end_time := clock_timestamp();

    RAISE NOTICE 'Products loaded successfully. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Load Carts
    -- =====================================================

    start_time := clock_timestamp();

    TRUNCATE TABLE silver.carts;

    INSERT INTO silver.carts
    SELECT
        (payload->>'id')::INT,
        (payload->>'userId')::INT,
        (payload->>'total')::NUMERIC(10,2),
        (payload->>'discountedTotal')::NUMERIC(10,2),
        (payload->>'totalProducts')::INT,
        (payload->>'totalQuantity')::INT,
        load_timestamp
    FROM bronze.raw_carts;

    end_time := clock_timestamp();

    RAISE NOTICE 'Carts loaded successfully. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Load Cart Products
    -- =====================================================

    start_time := clock_timestamp();

    TRUNCATE TABLE silver.cart_products;

    INSERT INTO silver.cart_products
    SELECT
        (rc.payload::jsonb ->> 'id')::INTEGER AS cart_id,
        (product ->> 'id')::INTEGER AS product_id,
        product ->> 'title' AS product_name,
        (product ->> 'price')::NUMERIC AS price,
        product ->> 'thumbnail' AS thumbnail
    FROM bronze.raw_carts rc
    CROSS JOIN LATERAL jsonb_array_elements(
        rc.payload::jsonb -> 'products'
    ) AS product;

    end_time := clock_timestamp();

    RAISE NOTICE 'Cart products loaded successfully. Time: %',
        end_time - start_time;


    -- =====================================================
    -- Completion
    -- =====================================================

    RAISE NOTICE '========================================';
    RAISE NOTICE 'Silver Layer Load Completed';
    RAISE NOTICE '========================================';

END;
$$;


-- Execute Silver Layer Load
CALL load_silver_layer();
