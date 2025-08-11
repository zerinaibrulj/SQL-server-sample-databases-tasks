--WILDCARDS

--%	Represents zero or more characters	bl% finds bl, black, blue, and blob
--_	Represents a single character	h_t finds hot, hat, and hit
--[]	Represents any single character within the brackets	h[oa]t finds hot and hat, but not hit
--^	Represents any character not in the brackets	h[^oa]t finds hit, but not hot and hat
---	Represents any single character within the specified range	c[a-b]t finds cat and cbt

--1.	Koristeæi bazu Northwind izdvojiti godinu, mjesec i dan datuma isporuke narudžbe.
SELECT YEAR(O.ShippedDate) Godina, MONTH(O.ShippedDate) Mjesec, DAY(O.ShippedDate) Dan
FROM Northwind.dbo.Orders AS O

--2.	Koristeæi bazu Northwind izraèunati koliko je godina prošlo od datum narudžbe do danas.
USE Northwind
SELECT DATEDIFF(YEAR, O.OrderDate, GETDATE()) 'Broj godina'
FROM Orders AS O

--3.	Koristeæi bazu Northwind dohvatiti sve zapise u kojima ime zaposlenika poèinje slovom A.
SELECT *
FROM Employees AS E
WHERE UPPER(E.FirstName) LIKE 'A%'

--4.	Koristeæi bazu Pubs dohvatiti sve zapise u kojima ime zaposlenika poèinje slovom A ili M.
SELECT *
FROM pubs.dbo.employee AS E
WHERE UPPER(E.fname) LIKE 'A%' OR UPPER(E.fname) LIKE 'M%'
--ILI
SELECT *
FROM pubs.dbo.employee AS E
WHERE UPPER(E.fname) LIKE '[AM]%'

--5.	Koristeæi bazu Northwind prikazati sve kupce koje u koloni ContactTitle sadrže pojam "manager".
SELECT *
FROM Customers AS C
WHERE LOWER(C.ContactTitle) LIKE '%manager%'

--6.	Koristeæi bazu Northwind dohvatiti sve kupce kod kojih se poštanski broj sastoji samo od cifara. 
SELECT *
FROM Customers AS C
WHERE C.PostalCode LIKE '[0-9]%' AND C.PostalCode NOT LIKE '%-%'
--ILI
SELECT *
FROM Customers AS C
WHERE C.PostalCode NOT LIKE '%[^0-9]%'
--ILI
SELECT *
FROM Customers AS C
WHERE ISNUMERIC(C.PostalCode)=1

--7.	Koristeæi bazu AdventureWorks2017 prikazati spojeno ime, srednje ime i prezime osobe. Uslov je da se izmeðu pojedinih segmenata nalazi space. Omoguæiti prikaz podataka i ako neki od podataka nije unijet. Prikazati samo jedinstvene zapise (bez ponavljanja istih zapisa). 
--Prikaz zapisa 
SELECT PP.FirstName,PP.MiddleName,PP.LastName
FROM AdventureWorks2017.Person.Person AS PP

--Spajanjem vrijednosti sa NULL izlaz polja postaje NULL
SELECT PP.FirstName + ' ' + PP.MiddleName + ' ' + PP.LastName
FROM AdventureWorks2017.Person.Person AS PP

--Provjera sporne NULL kolone i zamjena sa praznim prostorom
SELECT PP.FirstName + ' ' + ISNULL(PP.MiddleName, ' ') + ' ' + PP.LastName
FROM AdventureWorks2017.Person.Person AS PP

--Korištenje CONCAT funkcije u svrhu spajanja stingova.
SELECT CONCAT(PP.FirstName, ' ', PP.MiddleName, ' ', PP.LastName)
FROM AdventureWorks2017.Person.Person AS PP

--Finalni rezultat 2 naèina:
SELECT DISTINCT PP.FirstName + ' ' + ISNULL(PP.MiddleName, ' ')+ ' ' + PP.LastName
FROM AdventureWorks2017.Person.Person AS PP

SELECT DISTINCT CONCAT(PP.FirstName,' ',PP.MiddleName,' ',PP.LastName)
FROM AdventureWorks2017.Person.Person AS PP

--8.	Prikazati listu zaposlenika sa sljedeæim atributima: Id, ime, prezime, država i titula, gdje je Id 9 ili dolaze iz Amerike. 
SELECT E.EmployeeID, E.FirstName, E.LastName, E.Country, E.Title
FROM Northwind.dbo.Employees AS E
WHERE E.EmployeeID=9 OR UPPER(E.Country) LIKE 'USA'

--9.	 Prikazati podatke o narudžbama koje su napravljene prije 19.07.1996. godine. Izlaz treba da sadrži sljedeæe kolone: ID narudžbe, datum narudžbe, ID kupca, te grad. 
USE Northwind
SELECT O.OrderID, O.OrderDate, O.CustomerID, O.ShipCity
FROM Orders AS O
WHERE O.OrderDate < '1996-07-19'

--10.	Prikazati stavke narudžbe gdje je kolièina narudžbe bila veæa od 100 komada uz odobreni popust.
SELECT *
FROM [Order Details] AS OD
WHERE OD.Quantity>100 AND OD.Discount>0

--11.	 Prikazati ime kompanije kupca i kontakt telefon i to samo onih koji u svome imenu posjeduju rijeè „Restaurant“. Ukoliko naziv kompanije sadrži karakter (-), kupce izbaciti iz rezultata upita. 
SELECT C.CompanyName, C.Phone
FROM Customers AS C
WHERE LOWER(C.CompanyName) LIKE '%restaurant%' AND C.CompanyName NOT LIKE '%-%'

--12.	 Prikazati proizvode èiji naziv poèinje slovima „C“ ili „G“, drugo slovo može biti bilo koje, a treæe slovo u nazivu je „A“ ili „O“. 
SELECT *
FROM Products AS P
WHERE UPPER(P.ProductName) LIKE '[CG]_[AO]%'

--13.	Prikazati listu proizvoda èiji naziv poèinje slovima „L“ ili „T“, ili je ID proizvoda = 46. Lista treba da sadrži samo one proizvode èija se cijena po komadu kreæe izmeðu 10 i 50 (ukljuèujuæi graniène vrijednosti). Upit napisati na dva naèina. 
SELECT *
FROM Products AS P
WHERE (UPPER(P.ProductName) LIKE '[LT]%' OR P.ProductID=46) 
AND P.UnitPrice BETWEEN 10 AND 50
--ILI
SELECT *
FROM Products AS P
WHERE (UPPER(P.ProductName) LIKE '[LT]%' OR P.ProductID=46)
AND P.UnitPrice >= 10 AND P.UnitPrice <= 50

--14.	 Prikazati naziv proizvoda i cijenu, gdje je stanje na zalihama manje od naruèene kolièine. Takoðer, u rezultate upita ukljuèiti razliku izmeðu stanja zaliha i naruèene kolièine.   
SELECT P.ProductName, P.UnitPrice, P.UnitsInStock - P.UnitsOnOrder Razlika
FROM Products AS P
WHERE P.UnitsInStock < P.UnitsOnOrder

--15.	Prikazati sve podatke o dobavljaèima koji dolaze iz Španije ili Njemaèke a nemaju unesen broj faxa. Formatirati izlaz NULL vrijednosti na naèin da se prikaže umjesto NULL prikladno objašnjenje. Upit napisati na dva naèina. 
SELECT S.SupplierID, S.CompanyName, S.ContactName, S.ContactTitle, S.Address, S.City, S.Region, S.PostalCode, S.Country, S.Phone, ISNULL(S.Fax,'nepoznata vrijednost') AS Fax, S.HomePage
FROM Suppliers AS S
WHERE UPPER(S.Country) IN ('SPAIN','GERMANY') AND S.Fax IS NULL
--ILI
SELECT S.SupplierID, S.CompanyName, S.ContactName, S.ContactTitle, S.Address, S.City, S.Region, S.PostalCode, S.Country, S.Phone, ISNULL(S.Fax,'nepoznata vrijednost') AS Fax, S.HomePage
FROM Suppliers AS S
WHERE (UPPER(S.Country) LIKE'SPAIN'OR UPPER(S.Country) LIKE'GERMANY') AND S.Fax IS NULL

--16.	Prikazati listu autora sa sljedeæim kolonama: ID, ime i prezime (spojeno), grad i to samo one autore èiji ID poèinje brojem 8 ili dolaze iz grada „Salt Lake City“. Takoðer autorima status ugovora treba biti 1. Koristiti aliase nad kolonama.
USE pubs
SELECT A.au_id, A.au_fname + ' ' + A.au_lname 'Ime prezime', A.city, A.contract
FROM authors AS A
WHERE (A.au_id LIKE '8%' OR UPPER(A.city) LIKE 'SALT LAKE CITY') AND A.contract=1

--17.	Prikazati sve tipove knjiga bez duplikata. Listu sortirati u abecednom redoslijedu.   
SELECT DISTINCT T.type
FROM titles AS T
ORDER BY T.type

--18.	Prikazati listu prodaje knjiga sa sljedeæim kolonama: ID prodavnice, broj narudžbe i kolièinu, ali samo gdje je kolièina izmeðu 10 i 50, ukljuèujuæi i graniène vrijednosti. Rezultat upita sortirati po kolièini opadajuæim redoslijedom. Upit napisati na dva naèina.
SELECT S.stor_id, S.ord_num, S.qty Kolicina
FROM sales AS S
WHERE S.qty BETWEEN 10 AND 50
ORDER BY 3 DESC
--ILI
SELECT S.stor_id, S.ord_num, S.qty Kolicina
FROM sales AS S
WHERE S.qty >= 10 AND S.qty <= 50
ORDER BY 3 DESC
--19.	Prikazati listu knjiga sa sljedeæim kolonama: naslov, tip djela i cijena. Kao novu kolonu dodati 20% od prikazane cijene (npr. Ako je cijena 19.99 u novoj koloni treba da piše 3,998). Naziv kolone se treba zvati „20% od cijene“. Listu sortirati abecedno po tipu djela i po cijeni opadajuæim redoslijedom. Sa liste eliminisati one knjige koje nemeju pohranjenu vrijednost cijene. Modifikovati upit tako da uz veæ prikazane kolone se prikaže i cijena umanjena za 20 %. Naziv kolone treba da se zove „Cijena umanjena za 20%“.   
SELECT T.title, T.type, T.price, T.price*0.2 '20% od cijene', T.price*(1-0.2) 'Cijena umanjena za 20%'
FROM titles AS T
WHERE T.price IS NOT NULL
ORDER BY 2,3 DESC

--20.	Prikazati 10 kolièinski najveæih stavki prodaje. Lista treba da sadrži broj narudžbe, datum narudžbe i kolièinu. Provjeriti da li ima više stavki sa kolièinom kao posljednja u listi
USE pubs
SELECT TOP 10 WITH TIES S.ord_num, S.ord_date, S.qty
FROM sales AS S
ORDER BY 3 DESC




