INSERT INTO sales (game_id, na_sales, eu_sales, jp_sales, other_sales, global_sales, million_seller)
SELECT game_id, NA_Sales, EU_Sales, JP_Sales, Other_Sales, Global_Sales, million_seller
FROM temporary.sales;
