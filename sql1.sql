LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/transactions_info.xlsx - TRANSACTIONS (1).csv'
INTO TABLE transactions
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@date_new, Id_check, ID_client, Count_products, Sum_payment)
SET date_new = STR_TO_DATE(@date_new, '%d/%m/%Y');