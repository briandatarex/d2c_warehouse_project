# d2c_warehouse_project
# E-Commerce Data Warehouse

## Project Overview

This project builds a data warehouse from an e-commerce API dataset <DummyJson.com>, transforming raw transactional data into a structured analytical model.

The project focuses on the complete data warehousing process from raw API data through the Bronze and Silver layers, ending with a business-oriented Gold layer.

The dataset was not originally designed specifically for data warehousing, which required some practical decisions when modelling the final Gold layer.

## Objectives

* Extract e-commerce data from an API.
* Store the raw data in a Bronze layer.
* Transform and structure the data in the Silver layer.
* Build a business-oriented Gold layer for analysis.
* Establish clear relationships between customers, carts, products, and cart items.
* Document data limitations and modelling decisions.

## Technology Stack

* **Python** — API data extraction
* **SQL** — data transformation, modelling, and querying
* **Database** — data storage and warehousing

## Data Architecture

The project follows a three-layer architecture:

```text
API
 │
 ▼
Bronze Layer
 │
 ▼
Silver Layer
 │
 ▼
Gold Layer
```

### Bronze Layer

The Bronze layer contains data extracted from the API in its raw form.

Python was used to connect to the API and extract the source data before loading it into the warehouse.

The purpose of this layer is to preserve the original source data and provide a reliable foundation for downstream transformations.

### Silver Layer

The Silver layer contains structured and standardized data derived from the Bronze layer.

SQL was used to transform the source data, including:

* Extracting information from nested JSON structures
* Structuring repeated data
* Standardizing fields and data types
* Creating relationships between entities
* Preparing the data for dimensional/business modelling

Because the source dataset was already relatively clean, the Silver layer focused more on **structuring and transformation** than extensive data cleaning.

### Gold Layer

The Gold layer is the final layer of the warehouse.

The data was modelled into four main entities:

* **Users** — customer information
* **Carts** — shopping cart information
* **Cart Items** — individual products contained within carts
* **Products** — product information associated with the transactions

The Gold layer was designed around the information that could be reliably derived from the source data rather than attempting to reproduce every field available in the original API.

## Gold Layer Model

```text
Users
  │
  │
  ▼
Carts
  │
  ▼
Cart Items
  │
  │
  ▼
Products
```

The model allows cart activity to be connected to customers and individual products.

### Key Modelling Considerations

One of the main challenges discovered during the project was incomplete product information.

Most products appearing in the cart data did not have corresponding detailed product records. The available product information for these products was therefore limited primarily to identifiers, names, and prices derived from the transactional data.

Rather than artificially filling the missing attributes, the Gold layer retains only information that can be supported by the source data.

This limitation is documented as part of the project's data-quality considerations.

## Data Flow

```text
E-Commerce API
      │
      │ Python
      ▼
Raw Data
      │
      ▼
Bronze
      │
      │ SQL
      ▼
Silver
      │
      │ SQL
      ▼
Gold
 ┌────┼───────────┐
 ▼    ▼           ▼
Users Carts   Products
       │
       ▼
   Cart Items
```

## Project Structure

```text
project/
│
├── bronze/
│   └── ...
│
├── silver/
│   └── ...
│
├── gold/
│   └── ...
│
├── scripts/
│   └── ...
│
├── docs/
│   └── ...
│
└── README.md
```

*The exact project structure may vary depending on the implementation.*

## Tools & Skills Demonstrated

This project demonstrates practical experience with:

* API data extraction
* Python
* SQL
* Data warehousing
* Layered data architecture
* Data transformation
* JSON extraction
* Relational data modelling
* Entity relationships
* Data quality assessment
* Analytical data preparation
* Documentation of modelling decisions

## Project Status

**Completed:** Bronze, Silver, and Gold layers.

The Gold layer represents the final stage of this project.

Further analytical work is outside the scope of this project.

## Data Limitations

The source dataset has several limitations that affect the final model.

The most significant is incomplete product information. Product records are not available with the same level of detail for all products referenced by transactions.

Other modelling decisions and limitations are documented separately in the project documentation.

## Documentation

Additional documentation covers:

* Data architecture
* Bronze layer
* Silver layer
* Gold layer
* Gold-layer data dictionary
* Data quality and limitations
* Modelling decisions
