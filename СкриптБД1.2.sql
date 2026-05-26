ALTER TRIGGER [dbo].[TRG_UpdateOrderTotal]
ON [dbo].[OrderItems]
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- обновляем итоговую сумму только для существующих заказов
    UPDATE o
    SET o.TotalPrice = ISNULL((
        SELECT SUM(oi.UnitPrice * oi.Quantity)
        FROM OrderItems oi
        WHERE oi.OrderId = o.Id
    ), 0)
    FROM Orders o
    WHERE o.Id IN (
        SELECT DISTINCT OrderId FROM inserted
        UNION
        SELECT DISTINCT OrderId FROM deleted
    )
    AND EXISTS (SELECT 1 FROM Orders WHERE Id = o.Id);
END
