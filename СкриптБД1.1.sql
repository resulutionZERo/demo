
CREATE TABLE Orders (
    Id INT IDENTITY(1,1) PRIMARY KEY,                                 -- Номер заказа (автоматически)
    OrderDate DATETIME NOT NULL DEFAULT GETDATE(),                    -- Дата заказа (автоматически)
    DeliveryDate DATETIME NULL,                                       -- Дата доставки (назначает оператор)
    PickupPointId INT NOT NULL FOREIGN KEY REFERENCES PickupPoints(Id), -- Пункт выдачи
    UserId INT NOT NULL FOREIGN KEY REFERENCES Users(Id),             -- Клиент (авторизованный пользователь)
    PickupCode CHAR(3) NOT NULL CHECK (PickupCode LIKE '[0-9][0-9][0-9]'), -- Код для получения (3 цифры)
    Status NVARCHAR(50) NOT NULL CHECK (Status IN (N'Новый', N'В доставке', N'Завершен')), -- Статус заказа
    TotalPrice DECIMAL(10,2) NOT NULL DEFAULT 0.00                    -- Итоговая цена заказа со скидкой
);
GO


CREATE TABLE OrderItems (
    Id INT IDENTITY(1,1) PRIMARY KEY,                                 -- Уникальный ID строки заказа
    OrderId INT NOT NULL FOREIGN KEY REFERENCES Orders(Id) ON DELETE CASCADE, -- Связь с заказом
    ProductId INT NOT NULL FOREIGN KEY REFERENCES Products(Id),        -- Ссылка на товар
    Quantity INT NOT NULL CHECK (Quantity > 0),                        -- Количество выбранного товара
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),           -- Цена с учётом скидки
    LineTotal AS (Quantity * UnitPrice) PERSISTED                      -- Автоматический расчёт суммы по позиции
);
GO


CREATE TRIGGER trg_UpdateOrderTotal
ON OrderItems
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE o
    SET o.TotalPrice = (
        SELECT SUM(LineTotal)
        FROM OrderItems i
        WHERE i.OrderId = o.Id
    )
    FROM Orders o
    WHERE o.Id IN (
        SELECT DISTINCT OrderId FROM inserted
        UNION
        SELECT DISTINCT OrderId FROM deleted
    );
END;
GO
