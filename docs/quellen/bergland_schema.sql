CREATE TABLE shop.customer (
    customer_id  INT           NOT NULL,
    name         NVARCHAR(160) NOT NULL,
    email        NVARCHAR(254) NOT NULL,
    country_code NVARCHAR(2)   NOT NULL,
    CONSTRAINT PK__customer__CD65CB85FFE54384
        PRIMARY KEY CLUSTERED (customer_id)
);

CREATE TABLE shop.customer_source_map (
    branch_customer_ref NVARCHAR(32) NOT NULL,
    customer_id         INT          NOT NULL,
    CONSTRAINT PK__customer__245E9E2DC2DA5D51
        PRIMARY KEY CLUSTERED (branch_customer_ref),
    CONSTRAINT FK__customer___custo__6383C8BA
        FOREIGN KEY (customer_id) REFERENCES shop.customer (customer_id)
);

CREATE TABLE shop.dataset_info (
    dataset_version NVARCHAR(64)      NOT NULL,
    extract_at      DATETIMEOFFSET(0) NOT NULL,
    currency        NVARCHAR(3)       NOT NULL,
    CONSTRAINT PK__dataset___6998BBA45BD6BB87
        PRIMARY KEY CLUSTERED (dataset_version)
);

CREATE TABLE shop.employee (
    employee_id INT           NOT NULL,
    name        NVARCHAR(160) NOT NULL,
    boss_id     INT           NULL,
    CONSTRAINT PK__employee__C52E0BA84D9686A9
        PRIMARY KEY CLUSTERED (employee_id),
    CONSTRAINT FK__employee__boss_i__66603565
        FOREIGN KEY (boss_id) REFERENCES shop.employee (employee_id)
);

CREATE TABLE shop.product (
    product_id       INT           NOT NULL,
    sku              NVARCHAR(32)  NOT NULL,
    name             NVARCHAR(160) NOT NULL,
    category         NVARCHAR(100) NOT NULL,
    list_price_cents INT           NOT NULL,
    CONSTRAINT PK__product__47027DF5BCA7768A
        PRIMARY KEY CLUSTERED (product_id),
    CONSTRAINT UQ__product__DDDF4BE79E62827A
        UNIQUE NONCLUSTERED (sku)
);

CREATE TABLE shop.store (
    store_id     INT           NOT NULL,
    name         NVARCHAR(160) NOT NULL,
    country_code NVARCHAR(2)   NOT NULL,
    region       NVARCHAR(100) NOT NULL,
    CONSTRAINT PK__store__A2F2A30C5DA2E54E
        PRIMARY KEY CLUSTERED (store_id)
);

CREATE TABLE shop.sale (
    sale_id     NVARCHAR(64)      NOT NULL,
    order_ts    DATETIME2(0)      NOT NULL,
    customer_id INT               NOT NULL,
    employee_id INT               NOT NULL,
    store_id    INT               NOT NULL,
    status      NVARCHAR(40)      NOT NULL,
    updated_at  DATETIMEOFFSET(0) NOT NULL,
    CONSTRAINT PK__sale__E1EB00B25D858A33
        PRIMARY KEY CLUSTERED (sale_id),
    CONSTRAINT FK__sale__customer_i__6E01572D
        FOREIGN KEY (customer_id) REFERENCES shop.customer (customer_id),
    CONSTRAINT FK__sale__employee_i__6EF57B66
        FOREIGN KEY (employee_id) REFERENCES shop.employee (employee_id),
    CONSTRAINT FK__sale__store_id__6FE99F9F
        FOREIGN KEY (store_id) REFERENCES shop.store (store_id)
);

CREATE TABLE shop.sale_line (
    line_id          NVARCHAR(64) NOT NULL,
    sale_id          NVARCHAR(64) NOT NULL,
    product_id       INT          NOT NULL,
    quantity         INT          NOT NULL,
    unit_price_cents INT          NOT NULL,
    discount_pct     SMALLINT     NOT NULL,
    net_amount_cents BIGINT       NOT NULL,
    CONSTRAINT PK__sale_lin__F5AE5F62575FCCB0
        PRIMARY KEY CLUSTERED (line_id),
    CONSTRAINT FK__sale_line__sale___72C60C4A
        FOREIGN KEY (sale_id) REFERENCES shop.sale (sale_id),
    CONSTRAINT FK__sale_line__produ__73BA3083
        FOREIGN KEY (product_id) REFERENCES shop.product (product_id)
);
