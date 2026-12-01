/*
    ChickenEggSystemDB - Portable SQL Server setup script

    Target: SQL Server 2016 or newer.
    The database files are created in the SQL Server instance's default
    data and log directories. No laptop-specific paths are required.

    Run this entire script in SQL Server Management Studio or Azure Data Studio
    while connected to the SQL Server instance, using an account permitted
    to create databases and database objects.
*/
USE [master]
GO
/****** Object:  Database [ChickenEggSystemDB]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE DATABASE [ChickenEggSystemDB]
GO
ALTER DATABASE [ChickenEggSystemDB] SET COMPATIBILITY_LEVEL = 130
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [ChickenEggSystemDB].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
GO
USE [ChickenEggSystemDB]
GO
/****** Object:  Table [dbo].[Inventory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Inventory](
	[InventoryID] [int] IDENTITY(1,1) NOT NULL,
	[ProductID] [int] NOT NULL,
	[OnHandQuantity] [decimal](12, 3) NOT NULL,
	[ReservedQuantity] [decimal](12, 3) NOT NULL,
	[AvailableQuantity]  AS ([OnHandQuantity]-[ReservedQuantity]) PERSISTED,
	[LastUpdated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[InventoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[ProductID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProductCategories]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProductCategories](
	[CategoryID] [int] IDENTITY(1,1) NOT NULL,
	[CategoryName] [varchar](50) NOT NULL,
	[Description] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[CategoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[CategoryName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProductUnits]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProductUnits](
	[UnitID] [int] IDENTITY(1,1) NOT NULL,
	[UnitName] [varchar](50) NOT NULL,
	[Abbreviation] [varchar](15) NOT NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[UnitID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Abbreviation] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[UnitName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Products]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Products](
	[ProductID] [int] IDENTITY(1,1) NOT NULL,
	[CategoryID] [int] NOT NULL,
	[UnitID] [int] NOT NULL,
	[BreedID] [int] NULL,
	[ProductCode] [varchar](30) NOT NULL,
	[ProductName] [varchar](100) NOT NULL,
	[ProductType] [varchar](20) NOT NULL,
	[Description] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ProductID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[ProductCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_InventoryStatus]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_InventoryStatus]
AS
SELECT
    P.ProductID,
    P.ProductCode,
    P.ProductName,
    PC.CategoryName,
    PU.UnitName,
    ISNULL(I.OnHandQuantity, 0) AS OnHandQuantity,
    ISNULL(I.ReservedQuantity, 0) AS ReservedQuantity,
    ISNULL(I.AvailableQuantity, 0) AS AvailableQuantity,

    CASE
        WHEN I.ProductID IS NULL THEN 'No Inventory Record'
        WHEN I.OnHandQuantity = 0 THEN 'Out of Stock'
        WHEN I.AvailableQuantity = 0 THEN 'Fully Reserved'
        WHEN I.AvailableQuantity <= 5 THEN 'Low Stock'
        ELSE 'Available'
    END AS InventoryStatus

FROM dbo.Products P
INNER JOIN dbo.ProductCategories PC
    ON P.CategoryID = PC.CategoryID
INNER JOIN dbo.ProductUnits PU
    ON P.UnitID = PU.UnitID
LEFT JOIN dbo.Inventory I
    ON P.ProductID = I.ProductID
WHERE P.IsActive = 1;

GO
/****** Object:  Table [dbo].[Orders]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Orders](
	[OrderID] [int] IDENTITY(1,1) NOT NULL,
	[OrderCode] [varchar](30) NOT NULL,
	[CustomerID] [int] NOT NULL,
	[OrderDate] [datetime2](7) NOT NULL,
	[RequiredDate] [datetime2](7) NULL,
	[OrderType] [varchar](20) NOT NULL,
	[OrderStatus] [varchar](25) NOT NULL,
	[TotalAmount] [decimal](12, 2) NOT NULL,
	[Remarks] [varchar](500) NULL,
	[CreatedBy] [int] NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[OrderCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Customers]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Customers](
	[CustomerID] [int] IDENTITY(1,1) NOT NULL,
	[CustomerCode] [varchar](20) NOT NULL,
	[FullName] [varchar](150) NOT NULL,
	[ContactNumber] [varchar](20) NULL,
	[Email] [varchar](100) NULL,
	[Address] [varchar](255) NULL,
	[CreditLimit] [decimal](12, 2) NOT NULL,
	[CurrentBalance] [decimal](12, 2) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[CustomerID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[CustomerCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PreOrders]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PreOrders](
	[PreOrderID] [int] IDENTITY(1,1) NOT NULL,
	[PreOrderCode] [varchar](30) NOT NULL,
	[CustomerID] [int] NOT NULL,
	[OrderDate] [datetime2](7) NOT NULL,
	[ExpectedFulfillmentDate] [datetime2](7) NOT NULL,
	[PreOrderStatus] [varchar](25) NOT NULL,
	[TotalAmount] [decimal](12, 2) NOT NULL,
	[Remarks] [varchar](500) NULL,
	[CreatedBy] [int] NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PreOrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[PreOrderCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_CustomerOrderHistory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_CustomerOrderHistory]
AS

SELECT
    C.CustomerID,
    C.CustomerCode,
    C.FullName AS CustomerName,
    O.OrderID AS TransactionID,
    O.OrderCode AS TransactionCode,
    'Regular Order' AS TransactionType,
    O.OrderDate AS TransactionDate,
    O.RequiredDate AS ExpectedDate,
    O.TotalAmount,
    O.OrderStatus AS TransactionStatus,
    O.Remarks

FROM dbo.Orders O
INNER JOIN dbo.Customers C
    ON O.CustomerID = C.CustomerID

UNION ALL

SELECT
    C.CustomerID,
    C.CustomerCode,
    C.FullName AS CustomerName,
    PO.PreOrderID AS TransactionID,
    PO.PreOrderCode AS TransactionCode,
    'Pre-Order' AS TransactionType,
    PO.OrderDate AS TransactionDate,
    PO.ExpectedFulfillmentDate AS ExpectedDate,
    PO.TotalAmount,
    PO.PreOrderStatus AS TransactionStatus,
    PO.Remarks

FROM dbo.PreOrders PO
INNER JOIN dbo.Customers C
    ON PO.CustomerID = C.CustomerID;

GO
/****** Object:  Table [dbo].[Users]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[RoleID] [int] NULL,
	[FullName] [varchar](100) NOT NULL,
	[Username] [varchar](50) NOT NULL,
	[PasswordHash] [varchar](255) NOT NULL,
	[IsActive] [bit] NOT NULL,
	[DateCreated] [datetime2](7) NOT NULL,
	[ApprovalStatus] [varchar](20) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[Username] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Sales]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Sales](
	[SaleID] [int] IDENTITY(1,1) NOT NULL,
	[SaleCode] [varchar](30) NOT NULL,
	[CustomerID] [int] NOT NULL,
	[OrderID] [int] NULL,
	[PreOrderID] [int] NULL,
	[SaleDate] [datetime2](7) NOT NULL,
	[GrossAmount] [decimal](12, 2) NOT NULL,
	[DiscountAmount] [decimal](12, 2) NOT NULL,
	[NetAmount] [decimal](12, 2) NOT NULL,
	[SaleStatus] [varchar](20) NOT NULL,
	[RecordedBy] [int] NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[SaleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[SaleCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_SalesReport]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_SalesReport]
AS

SELECT
    S.SaleID,
    S.SaleCode,
    C.FullName AS CustomerName,
    O.OrderCode AS TransactionCode,
    'Regular Order' AS TransactionType,
    S.SaleDate,
    S.GrossAmount,
    S.DiscountAmount,
    S.NetAmount,
    S.SaleStatus,
    U.FullName AS RecordedBy

FROM dbo.Sales S
LEFT JOIN dbo.Customers C
    ON S.CustomerID = C.CustomerID
LEFT JOIN dbo.Orders O
    ON S.OrderID = O.OrderID
LEFT JOIN dbo.Users U
    ON S.RecordedBy = U.UserID
WHERE S.OrderID IS NOT NULL

UNION ALL

SELECT
    S.SaleID,
    S.SaleCode,
    C.FullName AS CustomerName,
    PO.PreOrderCode AS TransactionCode,
    'Pre-Order' AS TransactionType,
    S.SaleDate,
    S.GrossAmount,
    S.DiscountAmount,
    S.NetAmount,
    S.SaleStatus,
    U.FullName AS RecordedBy

FROM dbo.Sales S
LEFT JOIN dbo.Customers C
    ON S.CustomerID = C.CustomerID
LEFT JOIN dbo.PreOrders PO
    ON S.PreOrderID = PO.PreOrderID
LEFT JOIN dbo.Users U
    ON S.RecordedBy = U.UserID
WHERE S.PreOrderID IS NOT NULL;

GO
/****** Object:  Table [dbo].[Expenses]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Expenses](
	[ExpenseID] [int] IDENTITY(1,1) NOT NULL,
	[ExpenseCode] [varchar](30) NOT NULL,
	[ExpenseCategory] [varchar](100) NOT NULL,
	[Description] [varchar](255) NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[ExpenseDate] [datetime2](7) NOT NULL,
	[PaymentMethodID] [int] NULL,
	[ReferenceNumber] [varchar](100) NULL,
	[RecordedBy] [int] NOT NULL,
	[ExpenseStatus] [varchar](20) NOT NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[ExpenseID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[ExpenseCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PaymentMethods]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PaymentMethods](
	[PaymentMethodID] [int] IDENTITY(1,1) NOT NULL,
	[MethodName] [varchar](50) NOT NULL,
	[Description] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PaymentMethodID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[MethodName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_ExpensesReport]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_ExpensesReport]
AS
SELECT
    E.ExpenseID,
    E.ExpenseCode,
    E.ExpenseCategory,
    E.Description,
    E.Amount,
    E.ExpenseDate,
    PM.MethodName AS PaymentMethod,
    E.ReferenceNumber,
    U.FullName AS RecordedBy,
    E.ExpenseStatus,
    E.Remarks

FROM dbo.Expenses E
LEFT JOIN dbo.PaymentMethods PM
    ON E.PaymentMethodID = PM.PaymentMethodID
INNER JOIN dbo.Users U
    ON E.RecordedBy = U.UserID;

GO
/****** Object:  Table [dbo].[Payments]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Payments](
	[PaymentID] [int] IDENTITY(1,1) NOT NULL,
	[PaymentReference] [varchar](50) NOT NULL,
	[OrderID] [int] NULL,
	[PreOrderID] [int] NULL,
	[PaymentMethodID] [int] NOT NULL,
	[PaymentType] [varchar](20) NOT NULL,
	[Amount] [decimal](12, 2) NOT NULL,
	[PaymentDate] [datetime2](7) NOT NULL,
	[ReferenceNumber] [varchar](100) NULL,
	[PaymentStatus] [varchar](20) NOT NULL,
	[ReceivedBy] [int] NULL,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[PaymentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[PaymentReference] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Refunds]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Refunds](
	[RefundID] [int] IDENTITY(1,1) NOT NULL,
	[RefundReference] [varchar](50) NOT NULL,
	[PaymentID] [int] NOT NULL,
	[CancellationID] [int] NOT NULL,
	[RefundMethodID] [int] NULL,
	[RefundAmount] [decimal](12, 2) NOT NULL,
	[RefundDate] [datetime2](7) NOT NULL,
	[RefundStatus] [varchar](20) NOT NULL,
	[ProcessedBy] [int] NULL,
	[ReferenceNumber] [varchar](100) NULL,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[RefundID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[RefundReference] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[vw_PaymentBalances]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[vw_PaymentBalances]
AS

SELECT
    O.OrderID AS TransactionID,
    O.OrderCode AS TransactionCode,
    'Regular Order' AS TransactionType,
    C.CustomerID,
    C.FullName AS CustomerName,
    O.TotalAmount,
    ISNULL(P.TotalPayments, 0) AS TotalPayments,
    ISNULL(R.TotalRefunds, 0) AS TotalRefunds,

    O.TotalAmount
        - ISNULL(P.TotalPayments, 0)
        + ISNULL(R.TotalRefunds, 0) AS RemainingBalance,

    O.OrderStatus AS TransactionStatus

FROM dbo.Orders O
INNER JOIN dbo.Customers C
    ON O.CustomerID = C.CustomerID

OUTER APPLY
(
    SELECT SUM(P.Amount) AS TotalPayments
    FROM dbo.Payments P
    WHERE P.OrderID = O.OrderID
      AND P.PaymentStatus = 'Completed'
) P

OUTER APPLY
(
    SELECT SUM(R.RefundAmount) AS TotalRefunds
    FROM dbo.Refunds R
    INNER JOIN dbo.Payments RP
        ON R.PaymentID = RP.PaymentID
    WHERE RP.OrderID = O.OrderID
      AND R.RefundStatus = 'Completed'
) R

UNION ALL

SELECT
    PO.PreOrderID AS TransactionID,
    PO.PreOrderCode AS TransactionCode,
    'Pre-Order' AS TransactionType,
    C.CustomerID,
    C.FullName AS CustomerName,
    PO.TotalAmount,
    ISNULL(P.TotalPayments, 0) AS TotalPayments,
    ISNULL(R.TotalRefunds, 0) AS TotalRefunds,

    PO.TotalAmount
        - ISNULL(P.TotalPayments, 0)
        + ISNULL(R.TotalRefunds, 0) AS RemainingBalance,

    PO.PreOrderStatus AS TransactionStatus

FROM dbo.PreOrders PO
INNER JOIN dbo.Customers C
    ON PO.CustomerID = C.CustomerID

OUTER APPLY
(
    SELECT SUM(P.Amount) AS TotalPayments
    FROM dbo.Payments P
    WHERE P.PreOrderID = PO.PreOrderID
      AND P.PaymentStatus = 'Completed'
) P

OUTER APPLY
(
    SELECT SUM(R.RefundAmount) AS TotalRefunds
    FROM dbo.Refunds R
    INNER JOIN dbo.Payments RP
        ON R.PaymentID = RP.PaymentID
    WHERE RP.PreOrderID = PO.PreOrderID
      AND R.RefundStatus = 'Completed'
) R;

GO
/****** Object:  Table [dbo].[AuditLogs]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AuditLogs](
	[AuditLogID] [bigint] IDENTITY(1,1) NOT NULL,
	[UserID] [int] NULL,
	[ActionType] [varchar](50) NOT NULL,
	[TableName] [varchar](100) NOT NULL,
	[RecordID] [varchar](100) NULL,
	[Description] [varchar](500) NOT NULL,
	[OldValue] [nvarchar](max) NULL,
	[NewValue] [nvarchar](max) NULL,
	[IPAddress] [varchar](50) NULL,
	[ActionDate] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[AuditLogID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BreedCategories]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BreedCategories](
	[BreedCategoryID] [int] IDENTITY(1,1) NOT NULL,
	[BreedCategoryName] [varchar](50) NOT NULL,
	[Description] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[BreedCategoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BreedCategoryName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Breeds]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Breeds](
	[BreedID] [int] IDENTITY(1,1) NOT NULL,
	[BreedCategoryID] [int] NOT NULL,
	[BreedName] [varchar](100) NOT NULL,
	[Description] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[BreedID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[BreedName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[CashierSessions]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[CashierSessions](
	[SessionID] [int] IDENTITY(1,1) NOT NULL,
	[CashierID] [int] NOT NULL,
	[OpeningDate] [datetime2](7) NOT NULL,
	[ClosingDate] [datetime2](7) NULL,
	[OpeningCash] [decimal](12, 2) NOT NULL,
	[ExpectedCash] [decimal](12, 2) NULL,
	[ActualCash] [decimal](12, 2) NULL,
	[CashDifference]  AS ([ActualCash]-[ExpectedCash]) PERSISTED,
	[SessionStatus] [varchar](20) NOT NULL,
	[OpeningRemarks] [varchar](500) NULL,
	[ClosingRemarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[SessionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ChickenVaccinationRecords]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ChickenVaccinationRecords](
	[VaccinationID] [int] IDENTITY(1,1) NOT NULL,
	[ChickenTagNumber] [varchar](50) NOT NULL,
	[ProductID] [int] NOT NULL,
	[VaccineName] [varchar](150) NOT NULL,
	[Dosage] [varchar](100) NULL,
	[VaccinationDate] [date] NOT NULL,
	[NextVaccinationDate] [date] NULL,
	[AdministeredBy] [int] NOT NULL,
	[Remarks] [varchar](500) NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[VaccinationID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Deliveries]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Deliveries](
	[DeliveryID] [int] IDENTITY(1,1) NOT NULL,
	[DeliveryCode] [varchar](30) NOT NULL,
	[FulfillmentID] [int] NOT NULL,
	[DriverID] [int] NULL,
	[DeliveryAddress] [varchar](255) NOT NULL,
	[ScheduledDate] [datetime2](7) NULL,
	[DispatchDate] [datetime2](7) NULL,
	[DeliveredDate] [datetime2](7) NULL,
	[DeliveryStatus] [varchar](25) NOT NULL,
	[RecipientName] [varchar](150) NULL,
	[RecipientContact] [varchar](20) NULL,
	[ProofOfDeliveryPath] [varchar](500) NULL,
	[DeliveryRemarks] [varchar](500) NULL,
	[CreatedBy] [int] NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[DeliveryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[FulfillmentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[DeliveryCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DeliveryAssignmentHistory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DeliveryAssignmentHistory](
	[AssignmentHistoryID] [int] IDENTITY(1,1) NOT NULL,
	[DeliveryID] [int] NOT NULL,
	[PreviousDriverID] [int] NULL,
	[NewDriverID] [int] NOT NULL,
	[AssignedBy] [int] NOT NULL,
	[AssignmentDate] [datetime2](7) NOT NULL,
	[Reason] [varchar](255) NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[AssignmentHistoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[DeliveryStatusHistory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DeliveryStatusHistory](
	[HistoryID] [int] IDENTITY(1,1) NOT NULL,
	[DeliveryID] [int] NOT NULL,
	[PreviousStatus] [varchar](25) NULL,
	[NewStatus] [varchar](25) NOT NULL,
	[ChangedBy] [int] NULL,
	[ChangeDate] [datetime2](7) NOT NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[HistoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[FulfillmentItems]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FulfillmentItems](
	[FulfillmentItemID] [int] IDENTITY(1,1) NOT NULL,
	[FulfillmentID] [int] NOT NULL,
	[OrderItemID] [int] NULL,
	[PreOrderItemID] [int] NULL,
	[Quantity] [decimal](12, 3) NOT NULL,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[FulfillmentItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Fulfillments]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Fulfillments](
	[FulfillmentID] [int] IDENTITY(1,1) NOT NULL,
	[FulfillmentCode] [varchar](30) NOT NULL,
	[OrderID] [int] NULL,
	[PreOrderID] [int] NULL,
	[FulfillmentDate] [datetime2](7) NOT NULL,
	[FulfillmentStatus] [varchar](20) NOT NULL,
	[PreparedBy] [int] NULL,
	[Remarks] [varchar](500) NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[FulfillmentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[FulfillmentCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InventoryLosses]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InventoryLosses](
	[LossID] [int] IDENTITY(1,1) NOT NULL,
	[LossCode] [varchar](30) NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [decimal](12, 2) NOT NULL,
	[LossType] [varchar](30) NOT NULL,
	[LossDate] [datetime2](7) NOT NULL,
	[Reason] [varchar](255) NOT NULL,
	[RecordedBy] [int] NOT NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[LossID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[LossCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InventoryMovements]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InventoryMovements](
	[MovementID] [int] IDENTITY(1,1) NOT NULL,
	[ProductID] [int] NOT NULL,
	[MovementType] [varchar](30) NOT NULL,
	[QuantityChange] [decimal](12, 3) NOT NULL,
	[ReservedQuantityChange] [decimal](12, 3) NOT NULL,
	[ReferenceType] [varchar](30) NULL,
	[ReferenceID] [int] NULL,
	[Reason] [varchar](255) NULL,
	[Remarks] [varchar](500) NULL,
	[RecordedBy] [int] NULL,
	[MovementDate] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[MovementID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[InventoryReservations]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[InventoryReservations](
	[ReservationID] [int] IDENTITY(1,1) NOT NULL,
	[ProductID] [int] NOT NULL,
	[OrderItemID] [int] NULL,
	[PreOrderItemID] [int] NULL,
	[ReservedQuantity] [decimal](12, 2) NOT NULL,
	[ReleasedQuantity] [decimal](12, 2) NOT NULL,
	[ReservationStatus] [varchar](20) NOT NULL,
	[ReservationDate] [datetime2](7) NOT NULL,
	[ReleasedDate] [datetime2](7) NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[ReservationID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OrderCancellations]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrderCancellations](
	[CancellationID] [int] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NULL,
	[PreOrderID] [int] NULL,
	[CancellationReason] [varchar](500) NOT NULL,
	[CancelledBy] [int] NOT NULL,
	[CancellationDate] [datetime2](7) NOT NULL,
	[CancellationStatus] [varchar](20) NOT NULL,
	[RefundStatus] [varchar](20) NOT NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[CancellationID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OrderItems]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrderItems](
	[OrderItemID] [int] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [decimal](12, 3) NOT NULL,
	[FulfilledQuantity] [decimal](12, 3) NOT NULL,
	[UnitPrice] [decimal](12, 2) NOT NULL,
	[Subtotal]  AS ([Quantity]*[UnitPrice]) PERSISTED,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[OrderItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[OrderStatusHistory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[OrderStatusHistory](
	[StatusHistoryID] [int] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NULL,
	[PreOrderID] [int] NULL,
	[PreviousStatus] [varchar](30) NULL,
	[NewStatus] [varchar](30) NOT NULL,
	[ChangedBy] [int] NOT NULL,
	[ChangeDate] [datetime2](7) NOT NULL,
	[Remarks] [varchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[StatusHistoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[PreOrderItems]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[PreOrderItems](
	[PreOrderItemID] [int] IDENTITY(1,1) NOT NULL,
	[PreOrderID] [int] NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [decimal](12, 3) NOT NULL,
	[FulfilledQuantity] [decimal](12, 3) NOT NULL,
	[UnitPrice] [decimal](12, 2) NOT NULL,
	[Subtotal]  AS ([Quantity]*[UnitPrice]) PERSISTED,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[PreOrderItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProductPriceHistory]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProductPriceHistory](
	[HistoryID] [int] IDENTITY(1,1) NOT NULL,
	[ProductID] [int] NOT NULL,
	[OldSellingPrice] [decimal](12, 2) NOT NULL,
	[NewSellingPrice] [decimal](12, 2) NOT NULL,
	[OldCostPrice] [decimal](12, 2) NOT NULL,
	[NewCostPrice] [decimal](12, 2) NOT NULL,
	[ChangedBy] [int] NULL,
	[ChangeDate] [datetime2](7) NOT NULL,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[HistoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ProductPrices]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ProductPrices](
	[PriceID] [int] IDENTITY(1,1) NOT NULL,
	[ProductID] [int] NOT NULL,
	[SellingPrice] [decimal](12, 2) NOT NULL,
	[CostPrice] [decimal](12, 2) NOT NULL,
	[EffectiveFrom] [datetime2](7) NOT NULL,
	[EffectiveTo] [datetime2](7) NULL,
	[IsCurrent] [bit] NOT NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PriceID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Receipts]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Receipts](
	[ReceiptID] [int] IDENTITY(1,1) NOT NULL,
	[ReceiptNumber] [varchar](50) NOT NULL,
	[SaleID] [int] NOT NULL,
	[IssueDate] [datetime2](7) NOT NULL,
	[ReceiptType] [varchar](20) NOT NULL,
	[Remarks] [varchar](255) NULL,
	[IssuedBy] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[ReceiptID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[SaleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[ReceiptNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[ReceivingItems]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ReceivingItems](
	[ReceivingItemID] [int] IDENTITY(1,1) NOT NULL,
	[ReceivingID] [int] NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [decimal](12, 3) NOT NULL,
	[UnitCost] [decimal](12, 2) NOT NULL,
	[Subtotal]  AS ([Quantity]*[UnitCost]) PERSISTED,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[ReceivingItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Receivings]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Receivings](
	[ReceivingID] [int] IDENTITY(1,1) NOT NULL,
	[ReceivingCode] [varchar](30) NOT NULL,
	[SupplierID] [int] NOT NULL,
	[SupplierInvoiceNumber] [varchar](50) NULL,
	[ReceivingDate] [datetime2](7) NOT NULL,
	[TotalAmount] [decimal](12, 2) NOT NULL,
	[ReceivingStatus] [varchar](20) NOT NULL,
	[Remarks] [varchar](500) NULL,
	[ReceivedBy] [int] NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ReceivingID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[ReceivingCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Roles]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Roles](
	[RoleID] [int] IDENTITY(1,1) NOT NULL,
	[RoleName] [varchar](50) NOT NULL,
	[Description] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[RoleID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[RoleName] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SaleItems]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SaleItems](
	[SaleItemID] [int] IDENTITY(1,1) NOT NULL,
	[SaleID] [int] NOT NULL,
	[ProductID] [int] NOT NULL,
	[Quantity] [decimal](12, 3) NOT NULL,
	[UnitPrice] [decimal](12, 2) NOT NULL,
	[Subtotal]  AS ([Quantity]*[UnitPrice]) PERSISTED,
	[Remarks] [varchar](255) NULL,
PRIMARY KEY CLUSTERED 
(
	[SaleItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Suppliers]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Suppliers](
	[SupplierID] [int] IDENTITY(1,1) NOT NULL,
	[SupplierCode] [varchar](30) NOT NULL,
	[SupplierName] [varchar](150) NOT NULL,
	[ContactPerson] [varchar](100) NULL,
	[ContactNumber] [varchar](20) NULL,
	[Email] [varchar](100) NULL,
	[Address] [varchar](255) NULL,
	[IsActive] [bit] NOT NULL,
	[DateCreated] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[SupplierID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED 
(
	[SupplierCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SystemSettings]    Script Date: 12/1/2026 8:35:33 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SystemSettings](
	[SettingID] [int] IDENTITY(1,1) NOT NULL,
	[BusinessName] [varchar](150) NOT NULL,
	[BusinessAddress] [varchar](255) NULL,
	[ContactNumber] [varchar](30) NULL,
	[Email] [varchar](150) NULL,
	[LogoPath] [varchar](500) NULL,
	[ReceiptFooter] [varchar](500) NULL,
	[CurrencyCode] [varchar](10) NOT NULL,
	[DateUpdated] [datetime2](7) NOT NULL,
	[UpdatedBy] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[SettingID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Index [IX_AuditLogs_ActionDate]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_AuditLogs_ActionDate] ON [dbo].[AuditLogs]
(
	[ActionDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Deliveries_DriverID_Status]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Deliveries_DriverID_Status] ON [dbo].[Deliveries]
(
	[DriverID] ASC,
	[DeliveryStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Expenses_ExpenseDate_Status]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Expenses_ExpenseDate_Status] ON [dbo].[Expenses]
(
	[ExpenseDate] ASC,
	[ExpenseStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_InventoryMovements_ProductID_Date]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_InventoryMovements_ProductID_Date] ON [dbo].[InventoryMovements]
(
	[ProductID] ASC,
	[MovementDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_InventoryReservations_ProductID_Status]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_InventoryReservations_ProductID_Status] ON [dbo].[InventoryReservations]
(
	[ProductID] ASC,
	[ReservationStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UX_OrderCancellations_Order]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_OrderCancellations_Order] ON [dbo].[OrderCancellations]
(
	[OrderID] ASC
)
WHERE ([OrderID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UX_OrderCancellations_PreOrder]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_OrderCancellations_PreOrder] ON [dbo].[OrderCancellations]
(
	[PreOrderID] ASC
)
WHERE ([PreOrderID] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_Orders_CustomerID_OrderDate]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Orders_CustomerID_OrderDate] ON [dbo].[Orders]
(
	[CustomerID] ASC,
	[OrderDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Payments_OrderID_Status]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Payments_OrderID_Status] ON [dbo].[Payments]
(
	[OrderID] ASC,
	[PaymentStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Payments_PreOrderID_Status]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Payments_PreOrderID_Status] ON [dbo].[Payments]
(
	[PreOrderID] ASC,
	[PaymentStatus] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_PreOrders_CustomerID_OrderDate]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_PreOrders_CustomerID_OrderDate] ON [dbo].[PreOrders]
(
	[CustomerID] ASC,
	[OrderDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [UX_ProductPrices_Current]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_ProductPrices_Current] ON [dbo].[ProductPrices]
(
	[ProductID] ASC
)
WHERE ([IsCurrent]=(1))
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_Receivings_ReceivingDate]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Receivings_ReceivingDate] ON [dbo].[Receivings]
(
	[ReceivingDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
/****** Object:  Index [IX_Sales_SaleDate]    Script Date: 12/1/2026 8:35:33 PM ******/
CREATE NONCLUSTERED INDEX [IX_Sales_SaleDate] ON [dbo].[Sales]
(
	[SaleDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dbo].[AuditLogs] ADD  DEFAULT (sysdatetime()) FOR [ActionDate]
GO
ALTER TABLE [dbo].[Breeds] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[CashierSessions] ADD  DEFAULT (sysdatetime()) FOR [OpeningDate]
GO
ALTER TABLE [dbo].[CashierSessions] ADD  DEFAULT ((0)) FOR [OpeningCash]
GO
ALTER TABLE [dbo].[CashierSessions] ADD  DEFAULT ('Open') FOR [SessionStatus]
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Customers] ADD  DEFAULT ((0)) FOR [CreditLimit]
GO
ALTER TABLE [dbo].[Customers] ADD  DEFAULT ((0)) FOR [CurrentBalance]
GO
ALTER TABLE [dbo].[Customers] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Customers] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Deliveries] ADD  DEFAULT ('Pending') FOR [DeliveryStatus]
GO
ALTER TABLE [dbo].[Deliveries] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory] ADD  DEFAULT (sysdatetime()) FOR [AssignmentDate]
GO
ALTER TABLE [dbo].[DeliveryStatusHistory] ADD  DEFAULT (sysdatetime()) FOR [ChangeDate]
GO
ALTER TABLE [dbo].[Expenses] ADD  DEFAULT (sysdatetime()) FOR [ExpenseDate]
GO
ALTER TABLE [dbo].[Expenses] ADD  DEFAULT ('Completed') FOR [ExpenseStatus]
GO
ALTER TABLE [dbo].[Fulfillments] ADD  DEFAULT (sysdatetime()) FOR [FulfillmentDate]
GO
ALTER TABLE [dbo].[Fulfillments] ADD  DEFAULT ('Pending') FOR [FulfillmentStatus]
GO
ALTER TABLE [dbo].[Fulfillments] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Inventory] ADD  DEFAULT ((0)) FOR [OnHandQuantity]
GO
ALTER TABLE [dbo].[Inventory] ADD  DEFAULT ((0)) FOR [ReservedQuantity]
GO
ALTER TABLE [dbo].[Inventory] ADD  DEFAULT (sysdatetime()) FOR [LastUpdated]
GO
ALTER TABLE [dbo].[InventoryLosses] ADD  DEFAULT (sysdatetime()) FOR [LossDate]
GO
ALTER TABLE [dbo].[InventoryMovements] ADD  DEFAULT ((0)) FOR [QuantityChange]
GO
ALTER TABLE [dbo].[InventoryMovements] ADD  DEFAULT ((0)) FOR [ReservedQuantityChange]
GO
ALTER TABLE [dbo].[InventoryMovements] ADD  DEFAULT (sysdatetime()) FOR [MovementDate]
GO
ALTER TABLE [dbo].[InventoryReservations] ADD  DEFAULT ((0)) FOR [ReleasedQuantity]
GO
ALTER TABLE [dbo].[InventoryReservations] ADD  DEFAULT ('Active') FOR [ReservationStatus]
GO
ALTER TABLE [dbo].[InventoryReservations] ADD  DEFAULT (sysdatetime()) FOR [ReservationDate]
GO
ALTER TABLE [dbo].[OrderCancellations] ADD  DEFAULT (sysdatetime()) FOR [CancellationDate]
GO
ALTER TABLE [dbo].[OrderCancellations] ADD  DEFAULT ('Completed') FOR [CancellationStatus]
GO
ALTER TABLE [dbo].[OrderCancellations] ADD  DEFAULT ('Pending') FOR [RefundStatus]
GO
ALTER TABLE [dbo].[OrderItems] ADD  DEFAULT ((0)) FOR [FulfilledQuantity]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT (sysdatetime()) FOR [OrderDate]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT ('Walk-in') FOR [OrderType]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT ('Pending') FOR [OrderStatus]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT ((0)) FOR [TotalAmount]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[OrderStatusHistory] ADD  DEFAULT (sysdatetime()) FOR [ChangeDate]
GO
ALTER TABLE [dbo].[PaymentMethods] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Payments] ADD  DEFAULT (sysdatetime()) FOR [PaymentDate]
GO
ALTER TABLE [dbo].[Payments] ADD  DEFAULT ('Completed') FOR [PaymentStatus]
GO
ALTER TABLE [dbo].[PreOrderItems] ADD  DEFAULT ((0)) FOR [FulfilledQuantity]
GO
ALTER TABLE [dbo].[PreOrders] ADD  DEFAULT (sysdatetime()) FOR [OrderDate]
GO
ALTER TABLE [dbo].[PreOrders] ADD  DEFAULT ('Pending') FOR [PreOrderStatus]
GO
ALTER TABLE [dbo].[PreOrders] ADD  DEFAULT ((0)) FOR [TotalAmount]
GO
ALTER TABLE [dbo].[PreOrders] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[ProductCategories] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[ProductPriceHistory] ADD  DEFAULT (sysdatetime()) FOR [ChangeDate]
GO
ALTER TABLE [dbo].[ProductPrices] ADD  DEFAULT ((0)) FOR [CostPrice]
GO
ALTER TABLE [dbo].[ProductPrices] ADD  DEFAULT (sysdatetime()) FOR [EffectiveFrom]
GO
ALTER TABLE [dbo].[ProductPrices] ADD  DEFAULT ((1)) FOR [IsCurrent]
GO
ALTER TABLE [dbo].[ProductPrices] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Products] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[ProductUnits] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Receipts] ADD  DEFAULT (sysdatetime()) FOR [IssueDate]
GO
ALTER TABLE [dbo].[Receipts] ADD  DEFAULT ('Sales') FOR [ReceiptType]
GO
ALTER TABLE [dbo].[Receivings] ADD  DEFAULT (sysdatetime()) FOR [ReceivingDate]
GO
ALTER TABLE [dbo].[Receivings] ADD  DEFAULT ((0)) FOR [TotalAmount]
GO
ALTER TABLE [dbo].[Receivings] ADD  DEFAULT ('Pending') FOR [ReceivingStatus]
GO
ALTER TABLE [dbo].[Receivings] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Refunds] ADD  DEFAULT (sysdatetime()) FOR [RefundDate]
GO
ALTER TABLE [dbo].[Refunds] ADD  DEFAULT ('Pending') FOR [RefundStatus]
GO
ALTER TABLE [dbo].[Roles] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Sales] ADD  DEFAULT (sysdatetime()) FOR [SaleDate]
GO
ALTER TABLE [dbo].[Sales] ADD  DEFAULT ((0)) FOR [GrossAmount]
GO
ALTER TABLE [dbo].[Sales] ADD  DEFAULT ((0)) FOR [DiscountAmount]
GO
ALTER TABLE [dbo].[Sales] ADD  DEFAULT ((0)) FOR [NetAmount]
GO
ALTER TABLE [dbo].[Sales] ADD  DEFAULT ('Completed') FOR [SaleStatus]
GO
ALTER TABLE [dbo].[Suppliers] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Suppliers] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[SystemSettings] ADD  DEFAULT ('PHP') FOR [CurrencyCode]
GO
ALTER TABLE [dbo].[SystemSettings] ADD  DEFAULT (sysdatetime()) FOR [DateUpdated]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (sysdatetime()) FOR [DateCreated]
GO
ALTER TABLE [dbo].[Users] ADD  CONSTRAINT [DF_Users_ApprovalStatus]  DEFAULT ('Pending') FOR [ApprovalStatus]
GO
ALTER TABLE [dbo].[AuditLogs]  WITH CHECK ADD  CONSTRAINT [FK_AuditLogs_Users] FOREIGN KEY([UserID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[AuditLogs] CHECK CONSTRAINT [FK_AuditLogs_Users]
GO
ALTER TABLE [dbo].[Breeds]  WITH CHECK ADD  CONSTRAINT [FK_Breeds_BreedCategories] FOREIGN KEY([BreedCategoryID])
REFERENCES [dbo].[BreedCategories] ([BreedCategoryID])
GO
ALTER TABLE [dbo].[Breeds] CHECK CONSTRAINT [FK_Breeds_BreedCategories]
GO
ALTER TABLE [dbo].[CashierSessions]  WITH CHECK ADD  CONSTRAINT [FK_CashierSessions_Users] FOREIGN KEY([CashierID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[CashierSessions] CHECK CONSTRAINT [FK_CashierSessions_Users]
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords]  WITH CHECK ADD  CONSTRAINT [FK_ChickenVaccinationRecords_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords] CHECK CONSTRAINT [FK_ChickenVaccinationRecords_Products]
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords]  WITH CHECK ADD  CONSTRAINT [FK_ChickenVaccinationRecords_Users] FOREIGN KEY([AdministeredBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords] CHECK CONSTRAINT [FK_ChickenVaccinationRecords_Users]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [FK_Deliveries_Driver] FOREIGN KEY([DriverID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [FK_Deliveries_Driver]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [FK_Deliveries_Fulfillments] FOREIGN KEY([FulfillmentID])
REFERENCES [dbo].[Fulfillments] ([FulfillmentID])
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [FK_Deliveries_Fulfillments]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [FK_Deliveries_Users] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [FK_Deliveries_Users]
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryAssignmentHistory_AssignedBy] FOREIGN KEY([AssignedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory] CHECK CONSTRAINT [FK_DeliveryAssignmentHistory_AssignedBy]
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryAssignmentHistory_Deliveries] FOREIGN KEY([DeliveryID])
REFERENCES [dbo].[Deliveries] ([DeliveryID])
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory] CHECK CONSTRAINT [FK_DeliveryAssignmentHistory_Deliveries]
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryAssignmentHistory_NewDriver] FOREIGN KEY([NewDriverID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory] CHECK CONSTRAINT [FK_DeliveryAssignmentHistory_NewDriver]
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryAssignmentHistory_PreviousDriver] FOREIGN KEY([PreviousDriverID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[DeliveryAssignmentHistory] CHECK CONSTRAINT [FK_DeliveryAssignmentHistory_PreviousDriver]
GO
ALTER TABLE [dbo].[DeliveryStatusHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryStatusHistory_Deliveries] FOREIGN KEY([DeliveryID])
REFERENCES [dbo].[Deliveries] ([DeliveryID])
GO
ALTER TABLE [dbo].[DeliveryStatusHistory] CHECK CONSTRAINT [FK_DeliveryStatusHistory_Deliveries]
GO
ALTER TABLE [dbo].[DeliveryStatusHistory]  WITH CHECK ADD  CONSTRAINT [FK_DeliveryStatusHistory_Users] FOREIGN KEY([ChangedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[DeliveryStatusHistory] CHECK CONSTRAINT [FK_DeliveryStatusHistory_Users]
GO
ALTER TABLE [dbo].[Expenses]  WITH CHECK ADD  CONSTRAINT [FK_Expenses_PaymentMethods] FOREIGN KEY([PaymentMethodID])
REFERENCES [dbo].[PaymentMethods] ([PaymentMethodID])
GO
ALTER TABLE [dbo].[Expenses] CHECK CONSTRAINT [FK_Expenses_PaymentMethods]
GO
ALTER TABLE [dbo].[Expenses]  WITH CHECK ADD  CONSTRAINT [FK_Expenses_Users] FOREIGN KEY([RecordedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Expenses] CHECK CONSTRAINT [FK_Expenses_Users]
GO
ALTER TABLE [dbo].[FulfillmentItems]  WITH CHECK ADD  CONSTRAINT [FK_FulfillmentItems_Fulfillments] FOREIGN KEY([FulfillmentID])
REFERENCES [dbo].[Fulfillments] ([FulfillmentID])
GO
ALTER TABLE [dbo].[FulfillmentItems] CHECK CONSTRAINT [FK_FulfillmentItems_Fulfillments]
GO
ALTER TABLE [dbo].[FulfillmentItems]  WITH CHECK ADD  CONSTRAINT [FK_FulfillmentItems_OrderItems] FOREIGN KEY([OrderItemID])
REFERENCES [dbo].[OrderItems] ([OrderItemID])
GO
ALTER TABLE [dbo].[FulfillmentItems] CHECK CONSTRAINT [FK_FulfillmentItems_OrderItems]
GO
ALTER TABLE [dbo].[FulfillmentItems]  WITH CHECK ADD  CONSTRAINT [FK_FulfillmentItems_PreOrderItems] FOREIGN KEY([PreOrderItemID])
REFERENCES [dbo].[PreOrderItems] ([PreOrderItemID])
GO
ALTER TABLE [dbo].[FulfillmentItems] CHECK CONSTRAINT [FK_FulfillmentItems_PreOrderItems]
GO
ALTER TABLE [dbo].[Fulfillments]  WITH CHECK ADD  CONSTRAINT [FK_Fulfillments_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[Fulfillments] CHECK CONSTRAINT [FK_Fulfillments_Orders]
GO
ALTER TABLE [dbo].[Fulfillments]  WITH CHECK ADD  CONSTRAINT [FK_Fulfillments_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[Fulfillments] CHECK CONSTRAINT [FK_Fulfillments_PreOrders]
GO
ALTER TABLE [dbo].[Fulfillments]  WITH CHECK ADD  CONSTRAINT [FK_Fulfillments_Users] FOREIGN KEY([PreparedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Fulfillments] CHECK CONSTRAINT [FK_Fulfillments_Users]
GO
ALTER TABLE [dbo].[Inventory]  WITH CHECK ADD  CONSTRAINT [FK_Inventory_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[Inventory] CHECK CONSTRAINT [FK_Inventory_Products]
GO
ALTER TABLE [dbo].[InventoryLosses]  WITH CHECK ADD  CONSTRAINT [FK_InventoryLosses_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[InventoryLosses] CHECK CONSTRAINT [FK_InventoryLosses_Products]
GO
ALTER TABLE [dbo].[InventoryLosses]  WITH CHECK ADD  CONSTRAINT [FK_InventoryLosses_Users] FOREIGN KEY([RecordedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[InventoryLosses] CHECK CONSTRAINT [FK_InventoryLosses_Users]
GO
ALTER TABLE [dbo].[InventoryMovements]  WITH CHECK ADD  CONSTRAINT [FK_InventoryMovements_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[InventoryMovements] CHECK CONSTRAINT [FK_InventoryMovements_Products]
GO
ALTER TABLE [dbo].[InventoryMovements]  WITH CHECK ADD  CONSTRAINT [FK_InventoryMovements_Users] FOREIGN KEY([RecordedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[InventoryMovements] CHECK CONSTRAINT [FK_InventoryMovements_Users]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [FK_InventoryReservations_OrderItems] FOREIGN KEY([OrderItemID])
REFERENCES [dbo].[OrderItems] ([OrderItemID])
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [FK_InventoryReservations_OrderItems]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [FK_InventoryReservations_PreOrderItems] FOREIGN KEY([PreOrderItemID])
REFERENCES [dbo].[PreOrderItems] ([PreOrderItemID])
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [FK_InventoryReservations_PreOrderItems]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [FK_InventoryReservations_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [FK_InventoryReservations_Products]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [FK_OrderCancellations_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [FK_OrderCancellations_Orders]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [FK_OrderCancellations_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [FK_OrderCancellations_PreOrders]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [FK_OrderCancellations_Users] FOREIGN KEY([CancelledBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [FK_OrderCancellations_Users]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [FK_OrderItems_Orders]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [FK_OrderItems_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [FK_OrderItems_Products]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_Customers] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[Customers] ([CustomerID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_Customers]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_Users] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_Users]
GO
ALTER TABLE [dbo].[OrderStatusHistory]  WITH CHECK ADD  CONSTRAINT [FK_OrderStatusHistory_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[OrderStatusHistory] CHECK CONSTRAINT [FK_OrderStatusHistory_Orders]
GO
ALTER TABLE [dbo].[OrderStatusHistory]  WITH CHECK ADD  CONSTRAINT [FK_OrderStatusHistory_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[OrderStatusHistory] CHECK CONSTRAINT [FK_OrderStatusHistory_PreOrders]
GO
ALTER TABLE [dbo].[OrderStatusHistory]  WITH CHECK ADD  CONSTRAINT [FK_OrderStatusHistory_Users] FOREIGN KEY([ChangedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[OrderStatusHistory] CHECK CONSTRAINT [FK_OrderStatusHistory_Users]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_Orders]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_PaymentMethods] FOREIGN KEY([PaymentMethodID])
REFERENCES [dbo].[PaymentMethods] ([PaymentMethodID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_PaymentMethods]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_PreOrders]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [FK_Payments_Users] FOREIGN KEY([ReceivedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [FK_Payments_Users]
GO
ALTER TABLE [dbo].[PreOrderItems]  WITH CHECK ADD  CONSTRAINT [FK_PreOrderItems_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[PreOrderItems] CHECK CONSTRAINT [FK_PreOrderItems_PreOrders]
GO
ALTER TABLE [dbo].[PreOrderItems]  WITH CHECK ADD  CONSTRAINT [FK_PreOrderItems_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[PreOrderItems] CHECK CONSTRAINT [FK_PreOrderItems_Products]
GO
ALTER TABLE [dbo].[PreOrders]  WITH CHECK ADD  CONSTRAINT [FK_PreOrders_Customers] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[Customers] ([CustomerID])
GO
ALTER TABLE [dbo].[PreOrders] CHECK CONSTRAINT [FK_PreOrders_Customers]
GO
ALTER TABLE [dbo].[PreOrders]  WITH CHECK ADD  CONSTRAINT [FK_PreOrders_Users] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[PreOrders] CHECK CONSTRAINT [FK_PreOrders_Users]
GO
ALTER TABLE [dbo].[ProductPriceHistory]  WITH CHECK ADD  CONSTRAINT [FK_ProductPriceHistory_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[ProductPriceHistory] CHECK CONSTRAINT [FK_ProductPriceHistory_Products]
GO
ALTER TABLE [dbo].[ProductPriceHistory]  WITH CHECK ADD  CONSTRAINT [FK_ProductPriceHistory_Users] FOREIGN KEY([ChangedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[ProductPriceHistory] CHECK CONSTRAINT [FK_ProductPriceHistory_Users]
GO
ALTER TABLE [dbo].[ProductPrices]  WITH CHECK ADD  CONSTRAINT [FK_ProductPrices_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[ProductPrices] CHECK CONSTRAINT [FK_ProductPrices_Products]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_Breeds] FOREIGN KEY([BreedID])
REFERENCES [dbo].[Breeds] ([BreedID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_Breeds]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_ProductCategories] FOREIGN KEY([CategoryID])
REFERENCES [dbo].[ProductCategories] ([CategoryID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_ProductCategories]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [FK_Products_ProductUnits] FOREIGN KEY([UnitID])
REFERENCES [dbo].[ProductUnits] ([UnitID])
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [FK_Products_ProductUnits]
GO
ALTER TABLE [dbo].[Receipts]  WITH CHECK ADD  CONSTRAINT [FK_Receipts_Sales] FOREIGN KEY([SaleID])
REFERENCES [dbo].[Sales] ([SaleID])
GO
ALTER TABLE [dbo].[Receipts] CHECK CONSTRAINT [FK_Receipts_Sales]
GO
ALTER TABLE [dbo].[Receipts]  WITH CHECK ADD  CONSTRAINT [FK_Receipts_Users] FOREIGN KEY([IssuedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Receipts] CHECK CONSTRAINT [FK_Receipts_Users]
GO
ALTER TABLE [dbo].[ReceivingItems]  WITH CHECK ADD  CONSTRAINT [FK_ReceivingItems_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[ReceivingItems] CHECK CONSTRAINT [FK_ReceivingItems_Products]
GO
ALTER TABLE [dbo].[ReceivingItems]  WITH CHECK ADD  CONSTRAINT [FK_ReceivingItems_Receivings] FOREIGN KEY([ReceivingID])
REFERENCES [dbo].[Receivings] ([ReceivingID])
GO
ALTER TABLE [dbo].[ReceivingItems] CHECK CONSTRAINT [FK_ReceivingItems_Receivings]
GO
ALTER TABLE [dbo].[Receivings]  WITH CHECK ADD  CONSTRAINT [FK_Receivings_Suppliers] FOREIGN KEY([SupplierID])
REFERENCES [dbo].[Suppliers] ([SupplierID])
GO
ALTER TABLE [dbo].[Receivings] CHECK CONSTRAINT [FK_Receivings_Suppliers]
GO
ALTER TABLE [dbo].[Receivings]  WITH CHECK ADD  CONSTRAINT [FK_Receivings_Users] FOREIGN KEY([ReceivedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Receivings] CHECK CONSTRAINT [FK_Receivings_Users]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [FK_Refunds_Cancellations] FOREIGN KEY([CancellationID])
REFERENCES [dbo].[OrderCancellations] ([CancellationID])
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [FK_Refunds_Cancellations]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [FK_Refunds_PaymentMethods] FOREIGN KEY([RefundMethodID])
REFERENCES [dbo].[PaymentMethods] ([PaymentMethodID])
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [FK_Refunds_PaymentMethods]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [FK_Refunds_Payments] FOREIGN KEY([PaymentID])
REFERENCES [dbo].[Payments] ([PaymentID])
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [FK_Refunds_Payments]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [FK_Refunds_Users] FOREIGN KEY([ProcessedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [FK_Refunds_Users]
GO
ALTER TABLE [dbo].[SaleItems]  WITH CHECK ADD  CONSTRAINT [FK_SaleItems_Products] FOREIGN KEY([ProductID])
REFERENCES [dbo].[Products] ([ProductID])
GO
ALTER TABLE [dbo].[SaleItems] CHECK CONSTRAINT [FK_SaleItems_Products]
GO
ALTER TABLE [dbo].[SaleItems]  WITH CHECK ADD  CONSTRAINT [FK_SaleItems_Sales] FOREIGN KEY([SaleID])
REFERENCES [dbo].[Sales] ([SaleID])
GO
ALTER TABLE [dbo].[SaleItems] CHECK CONSTRAINT [FK_SaleItems_Sales]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [FK_Sales_Customers] FOREIGN KEY([CustomerID])
REFERENCES [dbo].[Customers] ([CustomerID])
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [FK_Sales_Customers]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [FK_Sales_Orders] FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [FK_Sales_Orders]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [FK_Sales_PreOrders] FOREIGN KEY([PreOrderID])
REFERENCES [dbo].[PreOrders] ([PreOrderID])
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [FK_Sales_PreOrders]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [FK_Sales_Users] FOREIGN KEY([RecordedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [FK_Sales_Users]
GO
ALTER TABLE [dbo].[SystemSettings]  WITH CHECK ADD  CONSTRAINT [FK_SystemSettings_Users] FOREIGN KEY([UpdatedBy])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[SystemSettings] CHECK CONSTRAINT [FK_SystemSettings_Users]
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [FK_Users_Roles] FOREIGN KEY([RoleID])
REFERENCES [dbo].[Roles] ([RoleID])
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [FK_Users_Roles]
GO
ALTER TABLE [dbo].[CashierSessions]  WITH CHECK ADD  CONSTRAINT [CK_CashierSessions_ActualCash] CHECK  (([ActualCash] IS NULL OR [ActualCash]>=(0)))
GO
ALTER TABLE [dbo].[CashierSessions] CHECK CONSTRAINT [CK_CashierSessions_ActualCash]
GO
ALTER TABLE [dbo].[CashierSessions]  WITH CHECK ADD  CONSTRAINT [CK_CashierSessions_ExpectedCash] CHECK  (([ExpectedCash] IS NULL OR [ExpectedCash]>=(0)))
GO
ALTER TABLE [dbo].[CashierSessions] CHECK CONSTRAINT [CK_CashierSessions_ExpectedCash]
GO
ALTER TABLE [dbo].[CashierSessions]  WITH CHECK ADD  CONSTRAINT [CK_CashierSessions_OpeningCash] CHECK  (([OpeningCash]>=(0)))
GO
ALTER TABLE [dbo].[CashierSessions] CHECK CONSTRAINT [CK_CashierSessions_OpeningCash]
GO
ALTER TABLE [dbo].[CashierSessions]  WITH CHECK ADD  CONSTRAINT [CK_CashierSessions_Status] CHECK  (([SessionStatus]='Closed' OR [SessionStatus]='Open'))
GO
ALTER TABLE [dbo].[CashierSessions] CHECK CONSTRAINT [CK_CashierSessions_Status]
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords]  WITH CHECK ADD  CONSTRAINT [CK_ChickenVaccinationRecords_NextDate] CHECK  (([NextVaccinationDate] IS NULL OR [NextVaccinationDate]>=[VaccinationDate]))
GO
ALTER TABLE [dbo].[ChickenVaccinationRecords] CHECK CONSTRAINT [CK_ChickenVaccinationRecords_NextDate]
GO
ALTER TABLE [dbo].[Customers]  WITH CHECK ADD  CONSTRAINT [CK_Customers_CreditLimit] CHECK  (([CreditLimit]>=(0)))
GO
ALTER TABLE [dbo].[Customers] CHECK CONSTRAINT [CK_Customers_CreditLimit]
GO
ALTER TABLE [dbo].[Customers]  WITH CHECK ADD  CONSTRAINT [CK_Customers_CurrentBalance] CHECK  (([CurrentBalance]>=(0)))
GO
ALTER TABLE [dbo].[Customers] CHECK CONSTRAINT [CK_Customers_CurrentBalance]
GO
ALTER TABLE [dbo].[Deliveries]  WITH CHECK ADD  CONSTRAINT [CK_Deliveries_Status] CHECK  (([DeliveryStatus]='Cancelled' OR [DeliveryStatus]='Failed' OR [DeliveryStatus]='Delivered' OR [DeliveryStatus]='Out for Delivery' OR [DeliveryStatus]='Preparing' OR [DeliveryStatus]='Assigned' OR [DeliveryStatus]='Pending'))
GO
ALTER TABLE [dbo].[Deliveries] CHECK CONSTRAINT [CK_Deliveries_Status]
GO
ALTER TABLE [dbo].[Expenses]  WITH CHECK ADD  CONSTRAINT [CK_Expenses_Amount] CHECK  (([Amount]>(0)))
GO
ALTER TABLE [dbo].[Expenses] CHECK CONSTRAINT [CK_Expenses_Amount]
GO
ALTER TABLE [dbo].[Expenses]  WITH CHECK ADD  CONSTRAINT [CK_Expenses_Status] CHECK  (([ExpenseStatus]='Cancelled' OR [ExpenseStatus]='Completed' OR [ExpenseStatus]='Pending'))
GO
ALTER TABLE [dbo].[Expenses] CHECK CONSTRAINT [CK_Expenses_Status]
GO
ALTER TABLE [dbo].[FulfillmentItems]  WITH CHECK ADD  CONSTRAINT [CK_FulfillmentItems_OneItem] CHECK  (([OrderItemID] IS NOT NULL AND [PreOrderItemID] IS NULL OR [OrderItemID] IS NULL AND [PreOrderItemID] IS NOT NULL))
GO
ALTER TABLE [dbo].[FulfillmentItems] CHECK CONSTRAINT [CK_FulfillmentItems_OneItem]
GO
ALTER TABLE [dbo].[FulfillmentItems]  WITH CHECK ADD  CONSTRAINT [CK_FulfillmentItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[FulfillmentItems] CHECK CONSTRAINT [CK_FulfillmentItems_Quantity]
GO
ALTER TABLE [dbo].[Fulfillments]  WITH CHECK ADD  CONSTRAINT [CK_Fulfillments_OneOrder] CHECK  (([OrderID] IS NOT NULL AND [PreOrderID] IS NULL OR [OrderID] IS NULL AND [PreOrderID] IS NOT NULL))
GO
ALTER TABLE [dbo].[Fulfillments] CHECK CONSTRAINT [CK_Fulfillments_OneOrder]
GO
ALTER TABLE [dbo].[Fulfillments]  WITH CHECK ADD  CONSTRAINT [CK_Fulfillments_Status] CHECK  (([FulfillmentStatus]='Cancelled' OR [FulfillmentStatus]='Completed' OR [FulfillmentStatus]='Processing' OR [FulfillmentStatus]='Pending'))
GO
ALTER TABLE [dbo].[Fulfillments] CHECK CONSTRAINT [CK_Fulfillments_Status]
GO
ALTER TABLE [dbo].[Inventory]  WITH CHECK ADD  CONSTRAINT [CK_Inventory_OnHand] CHECK  (([OnHandQuantity]>=(0)))
GO
ALTER TABLE [dbo].[Inventory] CHECK CONSTRAINT [CK_Inventory_OnHand]
GO
ALTER TABLE [dbo].[Inventory]  WITH CHECK ADD  CONSTRAINT [CK_Inventory_Reserved] CHECK  (([ReservedQuantity]>=(0) AND [ReservedQuantity]<=[OnHandQuantity]))
GO
ALTER TABLE [dbo].[Inventory] CHECK CONSTRAINT [CK_Inventory_Reserved]
GO
ALTER TABLE [dbo].[InventoryLosses]  WITH CHECK ADD  CONSTRAINT [CK_InventoryLosses_LossType] CHECK  (([LossType]='Other' OR [LossType]='Expired' OR [LossType]='Damage' OR [LossType]='Mortality' OR [LossType]='Spoilage' OR [LossType]='Breakage'))
GO
ALTER TABLE [dbo].[InventoryLosses] CHECK CONSTRAINT [CK_InventoryLosses_LossType]
GO
ALTER TABLE [dbo].[InventoryLosses]  WITH CHECK ADD  CONSTRAINT [CK_InventoryLosses_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[InventoryLosses] CHECK CONSTRAINT [CK_InventoryLosses_Quantity]
GO
ALTER TABLE [dbo].[InventoryMovements]  WITH CHECK ADD  CONSTRAINT [CK_InventoryMovements_Quantity] CHECK  (([QuantityChange]<>(0) OR [ReservedQuantityChange]<>(0)))
GO
ALTER TABLE [dbo].[InventoryMovements] CHECK CONSTRAINT [CK_InventoryMovements_Quantity]
GO
ALTER TABLE [dbo].[InventoryMovements]  WITH CHECK ADD  CONSTRAINT [CK_InventoryMovements_Type] CHECK  (([MovementType]='RETURN' OR [MovementType]='MORTALITY' OR [MovementType]='BREAKAGE' OR [MovementType]='SPOILAGE' OR [MovementType]='DAMAGE' OR [MovementType]='ADJUSTMENT' OR [MovementType]='RELEASE' OR [MovementType]='RESERVATION' OR [MovementType]='SALE' OR [MovementType]='RECEIVING'))
GO
ALTER TABLE [dbo].[InventoryMovements] CHECK CONSTRAINT [CK_InventoryMovements_Type]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [CK_InventoryReservations_OneItem] CHECK  (([OrderItemID] IS NOT NULL AND [PreOrderItemID] IS NULL OR [OrderItemID] IS NULL AND [PreOrderItemID] IS NOT NULL))
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [CK_InventoryReservations_OneItem]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [CK_InventoryReservations_Quantity] CHECK  (([ReservedQuantity]>(0) AND [ReleasedQuantity]>=(0) AND [ReleasedQuantity]<=[ReservedQuantity]))
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [CK_InventoryReservations_Quantity]
GO
ALTER TABLE [dbo].[InventoryReservations]  WITH CHECK ADD  CONSTRAINT [CK_InventoryReservations_Status] CHECK  (([ReservationStatus]='Released' OR [ReservationStatus]='Partially Released' OR [ReservationStatus]='Active'))
GO
ALTER TABLE [dbo].[InventoryReservations] CHECK CONSTRAINT [CK_InventoryReservations_Status]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [CK_OrderCancellations_OneOrder] CHECK  (([OrderID] IS NOT NULL AND [PreOrderID] IS NULL OR [OrderID] IS NULL AND [PreOrderID] IS NOT NULL))
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [CK_OrderCancellations_OneOrder]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [CK_OrderCancellations_Refund] CHECK  (([RefundStatus]='Retained' OR [RefundStatus]='Refunded' OR [RefundStatus]='Partially Refunded' OR [RefundStatus]='Not Applicable' OR [RefundStatus]='Pending'))
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [CK_OrderCancellations_Refund]
GO
ALTER TABLE [dbo].[OrderCancellations]  WITH CHECK ADD  CONSTRAINT [CK_OrderCancellations_Status] CHECK  (([CancellationStatus]='Rejected' OR [CancellationStatus]='Completed' OR [CancellationStatus]='Pending'))
GO
ALTER TABLE [dbo].[OrderCancellations] CHECK CONSTRAINT [CK_OrderCancellations_Status]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [CK_OrderItems_Fulfilled] CHECK  (([FulfilledQuantity]>=(0) AND [FulfilledQuantity]<=[Quantity]))
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [CK_OrderItems_Fulfilled]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [CK_OrderItems_Price] CHECK  (([UnitPrice]>=(0)))
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [CK_OrderItems_Price]
GO
ALTER TABLE [dbo].[OrderItems]  WITH CHECK ADD  CONSTRAINT [CK_OrderItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[OrderItems] CHECK CONSTRAINT [CK_OrderItems_Quantity]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Status] CHECK  (([OrderStatus]='Cancelled' OR [OrderStatus]='Completed' OR [OrderStatus]='Ready' OR [OrderStatus]='Partially Fulfilled' OR [OrderStatus]='Processing' OR [OrderStatus]='Confirmed' OR [OrderStatus]='Pending'))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Status]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Total] CHECK  (([TotalAmount]>=(0)))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Total]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Type] CHECK  (([OrderType]='Delivery' OR [OrderType]='Walk-in'))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Type]
GO
ALTER TABLE [dbo].[OrderStatusHistory]  WITH CHECK ADD  CONSTRAINT [CK_OrderStatusHistory_OneTransaction] CHECK  (([OrderID] IS NOT NULL AND [PreOrderID] IS NULL OR [OrderID] IS NULL AND [PreOrderID] IS NOT NULL))
GO
ALTER TABLE [dbo].[OrderStatusHistory] CHECK CONSTRAINT [CK_OrderStatusHistory_OneTransaction]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [CK_Payments_Amount] CHECK  (([Amount]>(0)))
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [CK_Payments_Amount]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [CK_Payments_OneOrder] CHECK  (([OrderID] IS NOT NULL AND [PreOrderID] IS NULL OR [OrderID] IS NULL AND [PreOrderID] IS NOT NULL))
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [CK_Payments_OneOrder]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [CK_Payments_Status] CHECK  (([PaymentStatus]='Voided' OR [PaymentStatus]='Failed' OR [PaymentStatus]='Completed' OR [PaymentStatus]='Pending'))
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [CK_Payments_Status]
GO
ALTER TABLE [dbo].[Payments]  WITH CHECK ADD  CONSTRAINT [CK_Payments_Type] CHECK  (([PaymentType]='Final' OR [PaymentType]='Full' OR [PaymentType]='Partial' OR [PaymentType]='Downpayment'))
GO
ALTER TABLE [dbo].[Payments] CHECK CONSTRAINT [CK_Payments_Type]
GO
ALTER TABLE [dbo].[PreOrderItems]  WITH CHECK ADD  CONSTRAINT [CK_PreOrderItems_Fulfilled] CHECK  (([FulfilledQuantity]>=(0) AND [FulfilledQuantity]<=[Quantity]))
GO
ALTER TABLE [dbo].[PreOrderItems] CHECK CONSTRAINT [CK_PreOrderItems_Fulfilled]
GO
ALTER TABLE [dbo].[PreOrderItems]  WITH CHECK ADD  CONSTRAINT [CK_PreOrderItems_Price] CHECK  (([UnitPrice]>=(0)))
GO
ALTER TABLE [dbo].[PreOrderItems] CHECK CONSTRAINT [CK_PreOrderItems_Price]
GO
ALTER TABLE [dbo].[PreOrderItems]  WITH CHECK ADD  CONSTRAINT [CK_PreOrderItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[PreOrderItems] CHECK CONSTRAINT [CK_PreOrderItems_Quantity]
GO
ALTER TABLE [dbo].[PreOrders]  WITH CHECK ADD  CONSTRAINT [CK_PreOrders_Status] CHECK  (([PreOrderStatus]='Cancelled' OR [PreOrderStatus]='Completed' OR [PreOrderStatus]='Ready' OR [PreOrderStatus]='Partially Fulfilled' OR [PreOrderStatus]='Processing' OR [PreOrderStatus]='Confirmed' OR [PreOrderStatus]='Pending'))
GO
ALTER TABLE [dbo].[PreOrders] CHECK CONSTRAINT [CK_PreOrders_Status]
GO
ALTER TABLE [dbo].[PreOrders]  WITH CHECK ADD  CONSTRAINT [CK_PreOrders_Total] CHECK  (([TotalAmount]>=(0)))
GO
ALTER TABLE [dbo].[PreOrders] CHECK CONSTRAINT [CK_PreOrders_Total]
GO
ALTER TABLE [dbo].[ProductPrices]  WITH CHECK ADD  CONSTRAINT [CK_ProductPrices_CostPrice] CHECK  (([CostPrice]>=(0)))
GO
ALTER TABLE [dbo].[ProductPrices] CHECK CONSTRAINT [CK_ProductPrices_CostPrice]
GO
ALTER TABLE [dbo].[ProductPrices]  WITH CHECK ADD  CONSTRAINT [CK_ProductPrices_Dates] CHECK  (([EffectiveTo] IS NULL OR [EffectiveTo]>[EffectiveFrom]))
GO
ALTER TABLE [dbo].[ProductPrices] CHECK CONSTRAINT [CK_ProductPrices_Dates]
GO
ALTER TABLE [dbo].[ProductPrices]  WITH CHECK ADD  CONSTRAINT [CK_ProductPrices_SellingPrice] CHECK  (([SellingPrice]>=(0)))
GO
ALTER TABLE [dbo].[ProductPrices] CHECK CONSTRAINT [CK_ProductPrices_SellingPrice]
GO
ALTER TABLE [dbo].[Products]  WITH CHECK ADD  CONSTRAINT [CK_Products_ProductType] CHECK  (([ProductType]='Other' OR [ProductType]='Chicken' OR [ProductType]='Egg'))
GO
ALTER TABLE [dbo].[Products] CHECK CONSTRAINT [CK_Products_ProductType]
GO
ALTER TABLE [dbo].[Receipts]  WITH CHECK ADD  CONSTRAINT [CK_Receipts_Type] CHECK  (([ReceiptType]='Payment' OR [ReceiptType]='Sales'))
GO
ALTER TABLE [dbo].[Receipts] CHECK CONSTRAINT [CK_Receipts_Type]
GO
ALTER TABLE [dbo].[ReceivingItems]  WITH CHECK ADD  CONSTRAINT [CK_ReceivingItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[ReceivingItems] CHECK CONSTRAINT [CK_ReceivingItems_Quantity]
GO
ALTER TABLE [dbo].[ReceivingItems]  WITH CHECK ADD  CONSTRAINT [CK_ReceivingItems_UnitCost] CHECK  (([UnitCost]>=(0)))
GO
ALTER TABLE [dbo].[ReceivingItems] CHECK CONSTRAINT [CK_ReceivingItems_UnitCost]
GO
ALTER TABLE [dbo].[Receivings]  WITH CHECK ADD  CONSTRAINT [CK_Receivings_Status] CHECK  (([ReceivingStatus]='Cancelled' OR [ReceivingStatus]='Completed' OR [ReceivingStatus]='Pending'))
GO
ALTER TABLE [dbo].[Receivings] CHECK CONSTRAINT [CK_Receivings_Status]
GO
ALTER TABLE [dbo].[Receivings]  WITH CHECK ADD  CONSTRAINT [CK_Receivings_TotalAmount] CHECK  (([TotalAmount]>=(0)))
GO
ALTER TABLE [dbo].[Receivings] CHECK CONSTRAINT [CK_Receivings_TotalAmount]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [CK_Refunds_Amount] CHECK  (([RefundAmount]>(0)))
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [CK_Refunds_Amount]
GO
ALTER TABLE [dbo].[Refunds]  WITH CHECK ADD  CONSTRAINT [CK_Refunds_Status] CHECK  (([RefundStatus]='Rejected' OR [RefundStatus]='Completed' OR [RefundStatus]='Approved' OR [RefundStatus]='Pending'))
GO
ALTER TABLE [dbo].[Refunds] CHECK CONSTRAINT [CK_Refunds_Status]
GO
ALTER TABLE [dbo].[SaleItems]  WITH CHECK ADD  CONSTRAINT [CK_SaleItems_Price] CHECK  (([UnitPrice]>=(0)))
GO
ALTER TABLE [dbo].[SaleItems] CHECK CONSTRAINT [CK_SaleItems_Price]
GO
ALTER TABLE [dbo].[SaleItems]  WITH CHECK ADD  CONSTRAINT [CK_SaleItems_Quantity] CHECK  (([Quantity]>(0)))
GO
ALTER TABLE [dbo].[SaleItems] CHECK CONSTRAINT [CK_SaleItems_Quantity]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [CK_Sales_Amounts] CHECK  (([GrossAmount]>=(0) AND [DiscountAmount]>=(0) AND [DiscountAmount]<=[GrossAmount] AND [NetAmount]>=(0) AND [NetAmount]=([GrossAmount]-[DiscountAmount])))
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [CK_Sales_Amounts]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [CK_Sales_OneOrder] CHECK  (([OrderID] IS NOT NULL AND [PreOrderID] IS NULL OR [OrderID] IS NULL AND [PreOrderID] IS NOT NULL))
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [CK_Sales_OneOrder]
GO
ALTER TABLE [dbo].[Sales]  WITH CHECK ADD  CONSTRAINT [CK_Sales_Status] CHECK  (([SaleStatus]='Partially Refunded' OR [SaleStatus]='Refunded' OR [SaleStatus]='Voided' OR [SaleStatus]='Completed'))
GO
ALTER TABLE [dbo].[Sales] CHECK CONSTRAINT [CK_Sales_Status]
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD  CONSTRAINT [CK_Users_ApprovalStatus] CHECK  (([ApprovalStatus]='Rejected' OR [ApprovalStatus]='Approved' OR [ApprovalStatus]='Pending'))
GO
ALTER TABLE [dbo].[Users] CHECK CONSTRAINT [CK_Users_ApprovalStatus]
GO
USE [master]
GO
GO