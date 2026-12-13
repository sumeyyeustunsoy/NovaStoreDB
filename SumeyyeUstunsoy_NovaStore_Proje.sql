-- NovaStore E-Ticaret Veri Yönetim Sistemi
-- Hazırlayan: Sümeyye Üstünsoy
-- SQL Server / T-SQL
-- Çalıştırma: SSMS'te dosyanın tamamını çalıştırın. CREATE DATABASE bölümü yeni veritabanı oluşturur.

/* ============================================================
   1. VERİ TABANI OLUŞTURMA
   ============================================================ */
USE master;
GO

IF DB_ID(N'NovaStoreDB') IS NULL
    CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

/* ============================================================
   2. TABLOLARI OLUŞTURMA (ana tablolar önce)
   ============================================================ */
CREATE TABLE dbo.Categories
(
    CategoryID   INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);
GO

CREATE TABLE dbo.Customers
(
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName   VARCHAR(50) NOT NULL,
    City       VARCHAR(20) NOT NULL,
    Email      VARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.Products
(
    ProductID   INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Price       DECIMAL(10,2) NOT NULL,
    Stock       INT NOT NULL CONSTRAINT DF_Products_Stock DEFAULT (0),
    CategoryID  INT NOT NULL,
    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID),
    CONSTRAINT CK_Products_Price CHECK (Price >= 0),
    CONSTRAINT CK_Products_Stock CHECK (Stock >= 0)
);
GO

CREATE TABLE dbo.Orders
(
    OrderID     INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID  INT NOT NULL,
    OrderDate   DATETIME NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()),
    TotalAmount DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Orders_Customers
        FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0)
);
GO

CREATE TABLE dbo.OrderDetails
(
    DetailID  INT IDENTITY(1,1) PRIMARY KEY,
    OrderID   INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity  INT NOT NULL,
    CONSTRAINT FK_OrderDetails_Orders
        FOREIGN KEY (OrderID) REFERENCES dbo.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Products
        FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID),
    CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity > 0)
);
GO

/* ============================================================
   3. ÖRNEK VERİLER (DML - INSERT)
   ============================================================ */
-- Görev 1: 5 kategori ekleme
INSERT INTO dbo.Categories (CategoryName)
VALUES ('Elektronik'), ('Giyim'), ('Kitap'), ('Kozmetik'), ('Ev ve Yasam');
GO

-- Görev 2: Her kategoriye ait toplam 12 ürün ekleme
INSERT INTO dbo.Products (ProductName, Price, Stock, CategoryID)
VALUES
('Kablosuz Kulaklik', 1200.00, 18, 1),
('Akilli Saat', 2500.00, 35, 1),
('Bluetooth Hoparlor', 950.00, 12, 1),
('USB-C Sarj Aleti', 450.00, 50, 1),
('Pamuklu Tisort', 400.00, 24, 2),
('Kot Pantolon', 1100.00, 8, 2),
('SQL''e Giris', 320.00, 40, 3),
('Veri Tabani Tasarimi', 450.00, 15, 3),
('Nemlendirici Krem', 280.00, 6, 4),
('Gunes Kremi', 390.00, 22, 4),
('Filtre Kahve Makinesi', 2200.00, 9, 5),
('Masa Lambasi', 850.00, 14, 5);
GO

-- Görev 3: 6 müşteri kaydı oluşturma
INSERT INTO dbo.Customers (FullName, City, Email)
VALUES
(N'Sümeyye Üstünsoy', 'Istanbul', 'sumeyye.ustunsoy@example.com'),
('Ayse Demir', 'Ankara', 'ayse.demir@example.com'),
('Mehmet Kaya', 'Izmir', 'mehmet.kaya@example.com'),
('Zeynep Celik', 'Bursa', 'zeynep.celik@example.com'),
('Elif Sahin', 'Antalya', 'elif.sahin@example.com'),
('Can Arslan', 'Istanbul', 'can.arslan@example.com');
GO

-- Görev 4: Farklı tarihlerde 8 sipariş ekleme
-- TotalAmount değerleri aşağıdaki OrderDetails satırlarının fiyat x adet toplamıyla uyumludur.
INSERT INTO dbo.Orders (CustomerID, OrderDate, TotalAmount)
VALUES
(1, '2026-11-20T10:15:00', 1520.00),
(2, '2026-11-21T14:30:00', 1080.00),
(3, '2026-11-23T09:05:00', 2950.00),
(4, '2026-11-24T16:45:00', 4100.00),
(5, '2026-11-26T12:10:00', 1490.00),
(1, '2026-11-28T18:20:00', 1750.00),
(6, '2026-11-29T11:00:00', 1600.00),
(2, '2026-11-30T13:25:00', 3100.00);
GO

INSERT INTO dbo.OrderDetails (OrderID, ProductID, Quantity)
VALUES
(1, 1, 1), (1, 7, 1),
(2, 5, 2), (2, 9, 1),
(3, 2, 1), (3, 8, 1),
(4, 3, 2), (4, 11, 1),
(5, 6, 1), (5, 10, 1),
(6, 4, 2), (6, 12, 1),
(7, 1, 1), (7, 5, 1),
(8, 2, 1), (8, 7, 1), (8, 9, 1);
GO

/* ============================================================
   4. SORGULAMA VE ANALİZ (DQL)
   ============================================================ */
-- Sorgu 1: Stok miktarı 20'den az ürünleri, stok miktarına göre azalan sırada listele
SELECT ProductName, Stock
FROM dbo.Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO

-- Sorgu 2: Müşteri, şehir, sipariş tarihi ve toplam tutar
SELECT c.FullName AS CustomerName,
       c.City,
       o.OrderDate,
       o.TotalAmount
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate;
GO

-- Sorgu 3: Ayse Demir'in aldigi urunleri ve kategorilerini listele
SELECT c.FullName AS CustomerName,
       p.ProductName,
       p.Price,
       cat.CategoryName
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderDetails AS od ON od.OrderID = o.OrderID
INNER JOIN dbo.Products AS p ON p.ProductID = od.ProductID
INNER JOIN dbo.Categories AS cat ON cat.CategoryID = p.CategoryID
WHERE c.FullName = 'Ayse Demir'
ORDER BY o.OrderDate, p.ProductName;
GO

-- Sorgu 4: Her kategoride bulunan ürün sayısı (ürünü olmayan kategori de listelenir)
SELECT cat.CategoryName,
       COUNT(p.ProductID) AS ProductCount
FROM dbo.Categories AS cat
LEFT JOIN dbo.Products AS p ON p.CategoryID = cat.CategoryID
GROUP BY cat.CategoryID, cat.CategoryName
ORDER BY cat.CategoryName;
GO

-- Sorgu 5: Müşteri başına toplam ciro; en çok harcayandan en aza
SELECT c.FullName AS CustomerName,
       COALESCE(SUM(o.TotalAmount), 0) AS TotalRevenue
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FullName
ORDER BY TotalRevenue DESC;
GO

-- Sorgu 6: Her siparişin bugüne kadar kaç gündür verilmiş olduğunu hesapla
SELECT OrderID,
       OrderDate,
       DATEDIFF(DAY, OrderDate, GETDATE()) AS DaysSinceOrder
FROM dbo.Orders
ORDER BY OrderDate;
GO

/* ============================================================
   5. VIEW OLUŞTURMA
   ============================================================ */
-- View mevcutsa yeniden oluşturabilmek için önce sil
DROP VIEW IF EXISTS dbo.vw_SiparisOzet;
GO

CREATE VIEW dbo.vw_SiparisOzet
AS
SELECT c.FullName AS CustomerName,
       o.OrderDate,
       p.ProductName,
       od.Quantity
FROM dbo.Customers AS c
INNER JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
INNER JOIN dbo.OrderDetails AS od ON od.OrderID = o.OrderID
INNER JOIN dbo.Products AS p ON p.ProductID = od.ProductID;
GO

-- View'i görüntüleme
SELECT *
FROM dbo.vw_SiparisOzet
ORDER BY OrderDate, CustomerName, ProductName;
GO

/* ============================================================
   6. EK OZELLIK: URUN DEGERLENDIRMELERI
   ============================================================ */
CREATE TABLE dbo.ProductReviews
(
    ReviewID   INT IDENTITY(1,1) PRIMARY KEY,
    ProductID  INT NOT NULL,
    CustomerID INT NOT NULL,
    Rating     TINYINT NOT NULL,
    ReviewText NVARCHAR(500) NOT NULL,
    ReviewDate DATETIME2 NOT NULL CONSTRAINT DF_ProductReviews_ReviewDate DEFAULT (SYSDATETIME()),
    CONSTRAINT FK_ProductReviews_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID),
    CONSTRAINT FK_ProductReviews_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT CK_ProductReviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO

INSERT INTO dbo.ProductReviews (ProductID, CustomerID, Rating, ReviewText)
VALUES
(1, 1, 5, N'Sesi net ve kullanimi rahat.'),
(2, 1, 4, N'Pil omru iyi.'),
(2, 2, 5, N'Fiyat performans urunu.'),
(3, 3, 4, N'Beklentimi karsiladi.'),
(5, 4, 3, N'Kumas kalitesi orta seviyede.'),
(7, 5, 5, N'Baslangic icin faydali.'),
(9, 6, 4, N'Cildi rahatsiz etmedi.'),
(12, 3, 5, N'Tasarimi hosuma gitti.');
GO

-- Urun yorumlarini urun ve musteri bilgileriyle listele.
SELECT pr.ReviewID,
       p.ProductName,
       c.FullName AS CustomerName,
       pr.Rating,
       pr.ReviewText,
       pr.ReviewDate
FROM dbo.ProductReviews AS pr
INNER JOIN dbo.Products AS p ON p.ProductID = pr.ProductID
INNER JOIN dbo.Customers AS c ON c.CustomerID = pr.CustomerID
ORDER BY pr.ReviewID;
GO

-- Her urun icin yorum sayisi ve ortalama puan; yorumsuz urunler de listelenir.
SELECT p.ProductName,
       COUNT(pr.ReviewID) AS ReviewCount,
       CAST(AVG(CAST(pr.Rating AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS AverageRating
FROM dbo.Products AS p
LEFT JOIN dbo.ProductReviews AS pr ON pr.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY AverageRating DESC, ReviewCount DESC, p.ProductName;
GO

/* ============================================================
   7. YEDEKLEME
   ============================================================ */
-- Önce SQL Server bilgisayarında C:\Yedek klasörünü oluşturun.
-- SQL Server hizmet hesabının bu klasöre yazma izni olmalıdır.
-- Bu komut veritabanının tam yedeğini belirtilen dosyaya alır.
-- Yedek dosyasi teslim icin zorunlu degildir; asagidaki komut ornek T-SQL'dir.
-- Komutu calistirmadan once C:\Yedek klasorunu olusturun ve SQL Server hizmet hesabina yazma izni verin.
-- BACKUP DATABASE [NovaStoreDB]
-- TO DISK = N'C:\Yedek\NovaStoreDB_2026-12-13_Final.bak'
-- WITH INIT, NAME = N'NovaStoreDB Full Backup 2026-12-13 Final';
GO

