LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/customer_info.xlsx - QUERY_FOR_ABT_CUSTOMERINFO_0002.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(id_clients, Total_amount, Gender, @Age, Count_city, Response_communication, Communication_3month, Tenure)
SET Age = NULLIF(@Age, '');  


