-- Создаём новую базу данных BukinShopGena
CREATE DATABASE BukinShopGena;
GO

-- Переходим в контекст этой базы
USE BukinShopGena;
GO

-- Создаём таблицу Users для хранения данных пользователей
CREATE TABLE Users (
    Id INT IDENTITY(1,1) PRIMARY KEY,   -- Уникальный идентификатор
    Role NVARCHAR(50) NOT NULL,         -- Роль пользователя
    FullName NVARCHAR(100) NOT NULL,    -- Полное имя
    Login NVARCHAR(100) NOT NULL UNIQUE,-- Логин (email)
    Password NVARCHAR(50) NOT NULL      -- Пароль
);
GO

-- Создание таблицы пунктов выдачи
CREATE TABLE PickupPoints (
    Id INT IDENTITY(1,1) PRIMARY KEY,  -- Уникальный идентификатор
    Address NVARCHAR(200) NOT NULL     -- Адрес пункта выдачи
);
GO

-- Создание таблицы товаров
CREATE TABLE Products (
    Id INT IDENTITY(1,1) PRIMARY KEY,                     -- Уникальный идентификатор
    Article NVARCHAR(20) NOT NULL UNIQUE,                 -- Артикул товара
    ProductName NVARCHAR(100) NOT NULL,                   -- Наименование товара
    Unit NVARCHAR(20) NOT NULL,                           -- Единица измерения
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),      -- Цена
    Supplier NVARCHAR(100) NOT NULL,                      -- Поставщик
    Manufacturer NVARCHAR(100) NOT NULL,                  -- Производитель
    Category NVARCHAR(100) NOT NULL,                      -- Категория товара
    DiscountPercent INT CHECK (DiscountPercent >= 0 AND DiscountPercent <= 100), -- Скидка %
    Quantity INT NOT NULL CHECK (Quantity >= 0),           -- Количество на складе
    Description NVARCHAR(500),                            -- Описание товара
    Photo NVARCHAR(255)                                   -- Путь или имя файла изображения
);
GO

ALTER TABLE Products
ADD FinalPrice AS (Price - (Price * DiscountPercent / 100.0)) PERSISTED;

ALTER TABLE Products DROP COLUMN FinalPrice;

ALTER TABLE Products ADD FinalPrice DECIMAL(10,2) NULL;
