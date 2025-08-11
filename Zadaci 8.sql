--1.	 Prikazati ime i prezime, broj godina staža, opis posla uposlenika te broj knjiga uposlenika koji su učestvovali u objavljivanju više od broja objavljenih naslova izdavača sa id 0736 a koji imaju više od 31 godine staža. Rezultate upita sortirati prema godinama staža rastućim i prema broju naslova u opadajućem redoslijedu. (Pubs) 
USE pubs

SELECT CONCAT(E.fname, ' ', E.lname) 'Ime i prezime', DATEDIFF(YEAR, E.hire_date, GETDATE()) 'Staž', J.job_desc 'Opis posla', COUNT(*) 'Broj naslova'
FROM employee AS E
	INNER JOIN jobs AS J ON E.job_id=J.job_id
	INNER JOIN publishers AS P ON E.pub_id=P.pub_id
	INNER JOIN titles AS T ON P.pub_id=T.pub_id
WHERE DATEDIFF(YEAR, E.hire_date, GETDATE())>31 
GROUP BY CONCAT(E.fname, ' ', E.lname), DATEDIFF(YEAR, E.hire_date, GETDATE()), J.job_desc
HAVING COUNT(*)>
				(SELECT COUNT(*)
				 FROM titles AS T
				 WHERE T.pub_id=0736)
ORDER BY 2, 4 DESC
GO

--2. Napisati upit kojim će se prikazati ime i prezime uposlenika koji rade na poziciji dizajnera, a koji su učestvovali u objavljivanju knjiga čija je prosječna prodata količina veća od prosječne prodane količine izdavačke kuće sa id 0877. U rezultatima upita prikazati i prosječnu prodanu količinu. (Pubs) 
USE pubs 

SELECT CONCAT(E.fname, ' ', E.lname) 'Ime i prezime ', AVG(S.qty) 'Prosjecna prodana vrijednost'
FROM employee AS E
	INNER JOIN jobs AS J ON E.job_id=J.job_id
	INNER JOIN publishers AS P ON E.pub_id=P.pub_id
	INNER JOIN titles AS T ON P.pub_id=T.pub_id
	INNER JOIN sales AS S ON T.title_id=S.title_id
WHERE J.job_desc LIKE '%Designer%' 
GROUP BY CONCAT(E.fname, ' ', E.lname)
HAVING AVG(S.qty)>
				  (SELECT AVG(S.qty)
				   FROM sales AS S
				   INNER JOIN titles AS T
				   ON T.title_id=S.title_id
				   WHERE T.pub_id =0877)

--3. Kreirati upit koji prikazuje sumaran iznos svih transakcija (šema Production) po godinama (uzeti u obzir i transakcije iz arhivske tabele). U rezultatu upita prikazati samo dvije kolone: kalendarska godina i ukupan iznos transakcija u godini. Iznos transakcije predstavlja umnožak količine i stvarne cijene.(AdventureWorks2017) 
USE AdventureWorks2017
SELECT T1.Godina,ROUND(SUM(T1.Ukupno),2) 'Ukupan iznos transakcija'
FROM (SELECT YEAR(TH.TransactionDate) Godina, SUM(TH.Quantity*TH.ActualCost) Ukupno
	  FROM Production.TransactionHistory AS TH
	  GROUP BY YEAR(TH.TransactionDate)
	  UNION ALL
	  SELECT YEAR(TH.TransactionDate) Godina, SUM(TH.Quantity*TH.ActualCost) Ukupno
	  FROM Production.TransactionHistoryArchive AS TH
	  GROUP BY YEAR(TH.TransactionDate)) AS T1
GROUP BY T1.Godina
ORDER BY 1 

--4.	Na osnovu pripremljene strukture baze podataka i importovanih zapisa,za potrebe menadžmenta je neophodno kreirati sljedeæe upite: (AdventureWorks2017)
--a) Upit koji prikazuje zaradu po proizvodu u 5. mjesecu 2013. godine (sa i bez popusta) 
--b) Upit koji prikazuje ukupnu zaradu po proizvodu u 2013. godini (sa i bez popusta) 
--c) Upit koji prikazuje ukupnu zaradu po godinama (sa i bez popusta) 
--d) Upit koji prikazuje zaradu po godinama i podkategorijama, ali samo proizvoda koji pripadaju kategoriji „Bikes“ (Mountain Bikes, Road Bikes, Touring Bikes). Rezultat upita prikazati kao na narednoj slici: 
USE AdventureWorks2017
--a Upit koji prikazuje zaradu po proizvodu u 5. mjesecu 2013. godine (sa i bez popusta)
SELECT PP.Name 'Naziv proizvoda',SUM(SOD.LineTotal) 'Zarada sa popustom', SUM(SOD.UnitPrice*SOD.OrderQty) 'Zarada bez popusta'
FROM Production.Product AS PP
INNER JOIN Sales.SalesOrderDetail AS SOD
ON PP.ProductID=SOD.ProductID
INNER JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID=SOH.SalesOrderID
WHERE YEAR(SOH.OrderDate)=2013 AND MONTH(SOH.OrderDate)=5
GROUP BY PP.Name

--b Upit koji prikazuje ukupnu zaradu po proizvodu u 2013. godini (sa i bez popusta) 
SELECT PP.Name 'Naziv proizvoda',SUM(SOD.LineTotal) 'Zarada sa popustom', SUM(SOD.UnitPrice*SOD.OrderQty) 'Zarada bez popusta'
FROM Production.Product AS PP
INNER JOIN Sales.SalesOrderDetail AS SOD
ON PP.ProductID=SOD.ProductID
INNER JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID=SOH.SalesOrderID
WHERE YEAR(SOH.OrderDate)=2013 
GROUP BY PP.Name

--c) Upit koji prikazuje ukupnu zaradu po godinama (sa i bez popusta)
SELECT YEAR(SOH.OrderDate) 'Godina', SUM(SOD.LineTotal) 'Zarada sa popustom', SUM(SOD.UnitPrice*SOD.OrderQty) 'Zarada bez popusta'
FROM Production.Product AS PP
INNER JOIN Sales.SalesOrderDetail AS SOD
ON PP.ProductID=SOD.ProductID
INNER JOIN Sales.SalesOrderHeader AS SOH
ON SOD.SalesOrderID=SOH.SalesOrderID
GROUP BY YEAR(SOH.OrderDate)

--Upit koji prikazuje zaradu sa popustom po godinama i podkategorijama, ali samo proizvoda koji pripadaju kategoriji „Bikes“ (Mountain Bikes, Road Bikes, Touring Bikes).
SELECT YEAR(SOHV.OrderDate), 
CAST((SELECT SUM(SOD.LineTotal) 'Ukupna vrijednost sa popustom'
		FROM Production.Product AS PP
		INNER JOIN Sales.SalesOrderDetail AS SOD
		ON PP.ProductID=SOD.ProductID
		INNER JOIN Sales.SalesOrderHeader AS SOH
		ON SOD.SalesOrderID=SOH.SalesOrderID
		INNER JOIN Production.ProductSubcategory AS PS
		ON PP.ProductSubcategoryID=PS.ProductSubcategoryID
		WHERE YEAR(SOH.OrderDate)=YEAR(SOHV.OrderDate) AND PS.Name LIKE 'Mountain Bikes') AS DECIMAL(18,2)) 'Mountain Bikes',
CAST((SELECT SUM(SOD.LineTotal) 'Ukupna vrijednost sa popustom'
		FROM Production.Product AS PP
		INNER JOIN Sales.SalesOrderDetail AS SOD
		ON PP.ProductID=SOD.ProductID
		INNER JOIN Sales.SalesOrderHeader AS SOH
		ON SOD.SalesOrderID=SOH.SalesOrderID
		INNER JOIN Production.ProductSubcategory AS PS
		ON PP.ProductSubcategoryID=PS.ProductSubcategoryID
		WHERE YEAR(SOH.OrderDate)=YEAR(SOHV.OrderDate) AND PS.Name LIKE 'Road Bikes')AS DECIMAL(18,2)) 'Road Bikes',
CAST(ISNULL((SELECT SUM(SOD.LineTotal) 'Ukupna vrijednost sa popustom'
		FROM Production.Product AS PP
		INNER JOIN Sales.SalesOrderDetail AS SOD
		ON PP.ProductID=SOD.ProductID
		INNER JOIN Sales.SalesOrderHeader AS SOH
		ON SOD.SalesOrderID=SOH.SalesOrderID
		INNER JOIN Production.ProductSubcategory AS PS
		ON PP.ProductSubcategoryID=PS.ProductSubcategoryID
		WHERE PS.Name LIKE 'Touring Bikes'AND YEAR(SOH.OrderDate)=YEAR(SOHV.OrderDate)),0)AS DECIMAL(18,2)) 'Touring Bikes'
FROM Sales.SalesOrderHeader AS SOHV
GROUP BY YEAR(SOHV.OrderDate)
ORDER BY 1

--5. Kreirati upit koji prikazuje četvrtu najveću satnicu uposlenika u preduzeću. U rezultatima upita prikazati pored vrijednosti satnice i ime i prezime zaposlenika. (AdventureWorks2017) 
USE AdventureWorks2017
SELECT TOP 1 *
FROM(SELECT TOP 4 PP.FirstName, PP.LastName, EPH.Rate
	 FROM HumanResources.EmployeePayHistory AS EPH
	 INNER JOIN HumanResources.Employee AS E ON EPH.BusinessEntityID=E.BusinessEntityID
	 INNER JOIN Person.Person AS PP ON EPH.BusinessEntityID=PP.BusinessEntityID
	 ORDER BY 3 DESC) AS PODQ
ORDER BY 3

--DRUGI NAÈIN
SELECT PODQ.FirstName, PODQ.LastName, PODQ.Rate
FROM(SELECT PP.FirstName, PP.LastName, EPH.Rate, 
	 ROW_NUMBER() OVER(ORDER BY EPH.Rate DESC) AS Redoslijed
	 FROM HumanResources.EmployeePayHistory AS EPH
	 INNER JOIN HumanResources.Employee AS E ON EPH.BusinessEntityID=E.BusinessEntityID
	 INNER JOIN Person.Person AS PP ON EPH.BusinessEntityID=PP.BusinessEntityID) AS PODQ
WHERE PODQ.Redoslijed=4

--6.	Kreirati upit koji će prikazati 50% zadnje kreiranih narudžbi. Upitom je potrebno prikazati identifikacijski broj narudžbe, datum narudžbe, kontakt ime kupca i ukupnu vrijednost narudžbe sa popustom. (Northwind)
USE Northwind
SELECT TOP 50  PERCENT O.OrderID, O.OrderDate, C.ContactName, 
ROUND(SUM(OD.UnitPrice*OD.Quantity*(1-OD.Discount)), 2)'Ukupna vrijednost narudžbe sa popustom'
FROM Customers AS C
	INNER JOIN Orders AS O ON C.CustomerID=O.CustomerID
	INNER JOIN [Order Details] AS OD ON O.OrderID=OD.OrderID
GROUP BY O.OrderID, O.OrderDate, C.ContactName
ORDER BY O.OrderDate DESC

--ILI

SELECT TOP ((SELECT COUNT(*) FROM Orders)/2) *
FROM(SELECT O.OrderID, O.OrderDate, C.ContactName, 
	 ROUND(SUM(OD.UnitPrice*OD.Quantity*(1-OD.Discount)), 2)'Ukupna vrijednost narudžbe sa popustom'
	 FROM Customers AS C
	 INNER JOIN Orders AS O ON C.CustomerID=O.CustomerID
	 INNER JOIN [Order Details] AS OD ON O.OrderID=OD.OrderID
	 GROUP BY O.OrderID, O.OrderDate, C.ContactName) AS PODQ
ORDER BY 2 DESC

--7.	Naæi proizvode èijom je prodajom ostvaren najmanji i najveæi ukupni promet (uzimajuæi u obzir i popust), a zatim odrediti razliku izmeðu najmanjeg prometa po proizvodu i prosjeènog prometa prodaje proizvoda, te najveæeg prometa po proizvodu i prosjeènog prometa prodaje proizvoda. Rezultate prikazati zaokružene na dvije decimale. Upit treba sadržavati nazive proizvoda sa njihovim ukupnim prometom te izraèunate razlike. Rezultate upita prikazati na 2 naèina kao na slikama. (AdventureWorks2017)
--PRVA SLIKA 
USE AdventureWorks2017
SELECT PODQ1.Name Proizvod, PODQ1.[Najmanji promet], PODQ2.Name Proizvod, PODQ2.[Najveći promet],
PODQ1.[Najmanji promet]-PODQ3.[Prosjecan promet] 'Razlika min-avg',
PODQ2.[Najveći promet]-PODQ3.[Prosjecan promet] 'Razlika max-avg'
FROM
	(SELECT TOP 1 P.Name, CAST(SUM(SOD.LineTotal) AS decimal(18,2)) 'Najmanji promet'
	 FROM Sales.SalesOrderDetail AS SOD
	 INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
	 GROUP BY P.Name
	 ORDER BY 2) AS PODQ1, --CROSS JOIN
	(SELECT TOP 1 P.Name, CAST(SUM(SOD.LineTotal) AS decimal(18,2)) 'Najveći promet'
	 FROM Sales.SalesOrderDetail AS SOD
	 INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
	 GROUP BY P.Name
	 ORDER BY 2 DESC) AS PODQ2, --CROSS JOIN
	(SELECT CAST(AVG(PODQ.[Ukupan promet]) AS decimal(18,2)) 'Prosjecan promet'
	 FROM(SELECT P.Name, SUM(SOD.LineTotal) 'Ukupan promet'
		  FROM Sales.SalesOrderDetail AS SOD
		  INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
		  GROUP BY P.Name) AS PODQ) AS PODQ3

--DRUGA SLIKA (PRVI NAČIN)
DECLARE @Prosjek DECIMAL(18,2)
SET @Prosjek= (SELECT CAST(AVG(PODQ.[Ukupan promet]) AS decimal(18,2)) 'Prosjecan promet'
				FROM(SELECT SOD.ProductID, SUM(SOD.LineTotal) 'Ukupan promet'
					 FROM Sales.SalesOrderDetail AS SOD
		             GROUP BY SOD.ProductID) AS PODQ)
SELECT *
FROM(SELECT TOP 1 P.Name, CAST(SUM(SOD.LineTotal) AS decimal(18,2)) 'Najmanji promet',
	 CAST(SUM(SOD.LineTotal) AS decimal(18,2)) - @Prosjek 'Razlike'
		 FROM Sales.SalesOrderDetail AS SOD
		 INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
		 GROUP BY P.Name
		 ORDER BY 2) AS PODQ1

UNION

SELECT *
FROM(SELECT TOP 1 P.Name, CAST(SUM(SOD.LineTotal) AS decimal(18,2)) 'Najveći promet',
CAST(SUM(SOD.LineTotal) AS decimal(18,2)) -@Prosjek 'Razlike'
	FROM Sales.SalesOrderDetail AS SOD
	INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
	GROUP BY P.Name
	ORDER BY 2 DESC) AS PODQ2

--DRUGA SLIKA (DRUGI NAČIN)
DECLARE @Prosjek DECIMAL(18,2)
SET @Prosjek= (SELECT CAST(AVG(PODQ.[Ukupan promet]) AS decimal(18,2)) 'Prosjecan promet'
				FROM(SELECT SOD.ProductID, SUM(SOD.LineTotal) 'Ukupan promet'
					 FROM Sales.SalesOrderDetail AS SOD
		             GROUP BY SOD.ProductID) AS PODQ)

SELECT PODQ.Name, PODQ.Promet, PODQ.Promet-@Prosjek 'Razlike'
FROM(SELECT P.Name, CAST(SUM(SOD.LineTotal) AS decimal(18,2)) 'Promet',
	 ROW_NUMBER() OVER (ORDER BY SUM(SOD.LineTotal)) 'RowAsc',
	 ROW_NUMBER() OVER (ORDER BY SUM(SOD.LineTotal) DESC) 'RowDesc'
	 FROM Sales.SalesOrderDetail AS SOD
	 INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
	 GROUP BY P.Name) AS PODQ
WHERE RowAsc=1 OR RowDesc=1
ORDER BY 3


