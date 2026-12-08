BEGIN;
CALL staging.reset_snapshot();
-- Two legitimate sales of the same property plus one rejected source row.
INSERT INTO staging.house_sales_raw (source_row,id,"date",price) VALUES
(1,'100','20141013T000000','250000'),
(2,'100','20150415T000000','280000'),
(3,'101','20141013T000000','-10');
-- Synthetic accepted rows are complete; raw fixture intentionally omits unused raw fields.
INSERT INTO staging.house_sales_clean VALUES
(1,'100','2014-10-13',250000,3,2,1200,5000,1,0,0,3,7,1200,0,1990,0,'98103',47.6,-122.3,1200,5000,false),
(2,'100','2015-04-15',280000,3,2,1200,5000,1,0,0,3,7,1200,0,1990,0,'98103',47.6,-122.3,1200,5000,false);
INSERT INTO staging.house_sales_rejected VALUES (3,'Synthetic invalid price');
CALL dw.load_snapshot();
CALL dw.load_snapshot();
DO $$ BEGIN
    IF (SELECT COUNT(*) FROM dw.fact_sales) <> 2 OR
       (SELECT COUNT(DISTINCT property_id) FROM dw.fact_sales) <> 1 OR
       (SELECT SUM(price) FROM dw.fact_sales) <> 530000 OR
       (SELECT sale_count FROM dw.mv_sales_cube WHERE grouping_mask = 7) IS DISTINCT FROM 2::bigint OR
       (SELECT total_price FROM dw.mv_sales_cube WHERE grouping_mask = 7) IS DISTINCT FROM 530000::numeric THEN
        RAISE EXCEPTION 'Smoke test failed';
    END IF;
    RAISE NOTICE 'smoke test passed';
END; $$;
ROLLBACK;
