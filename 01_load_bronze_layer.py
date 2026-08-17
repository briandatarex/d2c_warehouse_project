"""
Bronze Layer Ingestion

Purpose:
    Extract raw e-commerce data from the DummyJSON API and load it
    into the Bronze layer of the data warehouse.

Process:
    1. Retrieve the complete dataset from the API.
    2. Create the corresponding Bronze table if it does not exist.
    3. Store each API record as raw JSONB.
    4. Track load timestamps.
    5. Report the runtime and number of records loaded for each table.

Technology:
    Python      - API extraction and orchestration
    Requests    - API communication
    Psycopg2    - PostgreSQL connection and loading
"""

import json
import time

import psycopg2
import requests


BASE_URL = "https://dummyjson.com"

DB_PARAMS = {
    "host": "YOUR_HOST",
    "port": "YOUR_PORT",
    "user": "USERNAME",
    "password": "PASSWORD",
    "dbname": "NAME OF DATABASE"
}

# API endpoint : Bronze table
DATASETS = {
    "products": "raw_products",
    "users": "raw_users",
    "carts": "raw_carts"
}


def load_bronze():

    pipeline_start = time.perf_counter()

    print("=" * 60)
    print("BRONZE LAYER INGESTION")
    print("=" * 60)

    conn = None
    cur = None

    try:
        conn = psycopg2.connect(**DB_PARAMS)
        cur = conn.cursor()

        total_rows = 0

        for endpoint, table in DATASETS.items():

            print(f"\nLoading {endpoint}...")

            start = time.perf_counter()

            # --------------------------------------------------------
            # Step 1: Retrieve complete dataset from API
            # --------------------------------------------------------
            response = requests.get(
                f"{BASE_URL}/{endpoint}?limit=0",
                timeout=30
            )

            response.raise_for_status()

            data = response.json()
            records = data[endpoint]

            print(f"Retrieved {len(records)} records.")

            # --------------------------------------------------------
            # Step 2: Create Bronze table
            # --------------------------------------------------------
            cur.execute(f"""
                CREATE TABLE IF NOT EXISTS bronze.{table} (
                    id INTEGER PRIMARY KEY,
                    payload JSONB NOT NULL,
                    load_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
            """)

            # --------------------------------------------------------
            # Step 3: Load raw JSON
            # --------------------------------------------------------
            for record in records:

                cur.execute(
                    f"""
                    INSERT INTO bronze.{table} (
                        id,
                        payload
                    )
                    VALUES (%s, %s)
                    ON CONFLICT (id)
                    DO UPDATE SET
                        payload = EXCLUDED.payload,
                        load_timestamp = CURRENT_TIMESTAMP;
                    """,
                    (
                        record["id"],
                        json.dumps(record)
                    )
                )

            conn.commit()

            elapsed = time.perf_counter() - start
            total_rows += len(records)

            print(
                f"Loaded {len(records)} rows into bronze.{table}"
            )
            print(f"Completed in {elapsed:.2f} seconds")

        total_time = time.perf_counter() - pipeline_start

        print("\n" + "=" * 60)
        print("BRONZE LOAD COMPLETE")
        print("=" * 60)
        print(f"Tables Loaded : {len(DATASETS)}")
        print(f"Rows Loaded   : {total_rows}")
        print(f"Runtime       : {total_time:.2f} seconds")
        print("=" * 60)

    except Exception as e:

        if conn:
            conn.rollback()

        print("\nBRONZE LOAD FAILED")
        print(f"Error: {e}")

        raise

    finally:

        if cur:
            cur.close()

        if conn:
            conn.close()


if __name__ == "__main__":
    load_bronze()
```
