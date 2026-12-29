-- =============================================
-- Review Management Stored Procedures
-- =============================================

-- 1. Create Review
CREATE OR REPLACE PROCEDURE pr_create_review(
    IN p_member_id INTEGER,
    IN p_product_id INTEGER,
    IN p_rating INTEGER,
    IN p_review_text TEXT
)
AS $$
DECLARE
    v_purchase_count INTEGER;
BEGIN
    -- Validate rating
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    -- Validate review text
    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review text cannot be empty';
    END IF;

    -- Check whether the member exists
    IF NOT EXISTS (
        SELECT 1
        FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    -- Check whether the product exists
    IF NOT EXISTS (
        SELECT 1
        FROM product
        WHERE id = p_product_id
    ) THEN
        RAISE EXCEPTION 'Product does not exist';
    END IF;

    -- Check whether the member purchased the product
    SELECT COUNT(*)
    INTO v_purchase_count
    FROM sale_order so
    INNER JOIN sale_order_item soi
        ON so.id = soi.sale_order_id
    WHERE so.member_id = p_member_id
        AND soi.product_id = p_product_id
        AND so.status = 'COMPLETED';

    IF v_purchase_count = 0 THEN
        RAISE EXCEPTION 'You can only review products from completed orders';
    END IF;

    -- Insert the review
    INSERT INTO review (
        member_id,
        product_id,
        rating,
        review_text
    )
    VALUES (
        p_member_id,
        p_product_id,
        p_rating,
        p_review_text
    );

    IF FOUND THEN
        RAISE NOTICE 'Review created successfully';
    END IF;
END;
$$
LANGUAGE plpgsql;

-- 2. Update Review
CREATE OR REPLACE PROCEDURE update_review(
    IN p_review_id INTEGER,
    IN p_member_id INTEGER,
    IN p_rating INTEGER,
    IN p_review_text TEXT
)
AS $$
BEGIN
    -- Validate rating
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    -- Validate review text
    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review text cannot be empty';
    END IF;

    -- Update review belonging to the member
    UPDATE review
    SET rating = p_rating,
        review_text = p_review_text,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_review_id
        AND member_id = p_member_id;

    -- Check whether the update was successful
    IF FOUND THEN
        RAISE NOTICE 'Review updated successfully';
    ELSE
        RAISE EXCEPTION 'Review not found or permission denied';
    END IF;
END;
$$
LANGUAGE plpgsql;

-- 3. Delete Review
CREATE OR REPLACE PROCEDURE delete_review(
    IN p_review_id INTEGER,
    IN p_member_id INTEGER
)
AS $$
BEGIN
    -- Delete review belonging to the member
    DELETE FROM review
    WHERE id = p_review_id
        AND member_id = p_member_id;

    -- Check whether the deletion was successful
    IF FOUND THEN
        RAISE NOTICE 'Review deleted successfully';
    ELSE
        RAISE EXCEPTION 'Review not found or permission denied';
    END IF;
END;
$$
LANGUAGE plpgsql;

-- 4. Get Reviews
CREATE OR REPLACE FUNCTION get_reviews(
    p_member_id INTEGER
)
RETURNS TABLE (
    review_id INTEGER,
    member_id INTEGER,
    product_id INTEGER,
    rating INTEGER,
    review_text TEXT
)
AS $$
BEGIN
    -- Check whether the member exists
    IF NOT EXISTS (
        SELECT 1
        FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    -- Retrieve reviews for the specified product
    RETURN QUERY
    SELECT
        r.id,
        r.member_id,
        r.product_id,
        r.rating,
        r.review_text
    FROM review r
    WHERE r.member_id = p_member_id
    ORDER BY r.created_at DESC;
END;
$$
LANGUAGE plpgsql;

-- 5. Get Average Rating
CREATE OR REPLACE FUNCTION get_average_rating(
    p_product_id INTEGER
)
RETURNS NUMERIC
AS $$
DECLARE
    v_average_rating NUMERIC;
BEGIN
    -- Check whether the product exists
    IF NOT EXISTS (
        SELECT 1
        FROM product
        WHERE id = p_product_id
    ) THEN
        RAISE EXCEPTION 'Product does not exist';
    END IF;

    -- Calculate the average rating
    SELECT ROUND(AVG(rating), 2)
    INTO v_average_rating
    FROM review
    WHERE product_id = p_product_id;

    -- Return the average rating
    RETURN v_average_rating;
END;
$$
LANGUAGE plpgsql;

-- =============================================
-- Comment Management Stored Procedures
-- =============================================

-- 6. Create Comment
CREATE OR REPLACE PROCEDURE pr_create_comment (
    IN p_review_id INTEGER,
    IN p_member_id INTEGER,
    IN p_parent_comment_id INTEGER,
    IN p_comment_text TEXT
)
AS $$
DECLARE
    v_review_member_id INTEGER;
BEGIN
    -- Validate comment text
    IF p_comment_text IS NULL OR TRIM(p_comment_text) = '' THEN
        RAISE EXCEPTION 'Comment cannot be empty';
    END IF;

    -- Get the review author's member ID
    SELECT member_id
    INTO v_review_member_id
    FROM review
    WHERE id = p_review_id;

    -- Check whether the review exists
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    -- Prevent review authors from creating top-level comments
    IF p_parent_comment_id IS NULL
       AND v_review_member_id = p_member_id THEN
        RAISE EXCEPTION 'You cannot comment on your own review';
    END IF;

    -- Insert the comment
    INSERT INTO comment (
        review_id,
        member_id,
        parent_comment_id,
        comment_text
    )
    VALUES (
        p_review_id,
        p_member_id,
        p_parent_comment_id,
        p_comment_text
    );
END;
$$
LANGUAGE plpgsql;

-- 7. Get Comments
CREATE OR REPLACE FUNCTION get_comments(
    p_review_id INTEGER
)
RETURNS TABLE (
    comment_id INTEGER,
    member_id INTEGER,
    parent_comment_id INTEGER,
    comment_text TEXT,
    created_at TIMESTAMP
)
AS $$
BEGIN 
    IF NOT EXISTS (
        SELECT 1 
        FROM review
        WHERE id = p_review_id
    ) THEN 
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    RETURN QUERY
    SELECT 
        c.id,
        c.member_id,
        c.parent_comment_id,
        c.comment_text,
        c.created_at
    FROM comment c
    WHERE c.review_id = p_review_id
    ORDER BY c.created_at ASC;
END;
$$
LANGUAGE plpgsql;

-- 8. Delete Comment
CREATE OR REPLACE PROCEDURE delete_comment (
    IN p_comment_id INTEGER,
    IN p_member_id INTEGER
)
AS $$
BEGIN 
    -- Check whether the comment exists and belongs to the member
    IF NOT EXISTS (
        SELECT 1
        FROM comment
        WHERE id = p_comment_id
            AND member_id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Comment not found or you are not authorised to delete it';
    END IF;

    -- Check whether the comment has replies
    IF EXISTS (
        SELECT 1
        FROM comment
        WHERE parent_comment_id = p_comment_id
    ) THEN
        RAISE EXCEPTION 'Cannot delete a comment that has replies';
    END IF;

    -- Delete the comment
    DELETE FROM comment
    WHERE id = p_comment_id
        AND member_id = p_member_id;
END;
$$
LANGUAGE plpgsql;

-- =============================================
-- Admin Sales Summary
-- =============================================

-- 9. Get Sale Order Summary
CREATE OR REPLACE FUNCTION get_sale_order_summary (
    p_group_by TEXT DEFAULT 'product',
    p_start_date DATE DEFAULT NULL,
    p_end_date DATE DEFAULT NULL,
    p_gender CHAR(1) DEFAULT NULL,
    p_product_type VARCHAR(50) DEFAULT NULL,
    p_age_group TEXT DEFAULT NULL,
    p_status VARCHAR(10) DEFAULT NULL,
    p_sort_by TEXT DEFAULT 'total_sales',
    p_sort_direction TEXT DEFAULT 'DESC'
) 
RETURNS TABLE (
    group_value TEXT,
    total_orders BIGINT,
    total_quantity NUMERIC,
    total_sales NUMERIC,
    average_order_value NUMERIC,
    latest_order_date TIMESTAMP WITHOUT TIME ZONE
)
AS $$
BEGIN
    -- Validate grouping option
    IF p_group_by IS NULL OR p_group_by NOT IN (
        'order',
        'product',
        'gender',
        'product_type',
        'age_group',
        'member'
    ) THEN
        RAISE EXCEPTION 'Invalid grouping option';
    END IF;

    -- Validate sorting direction
    IF UPPER(p_sort_direction) NOT IN ('ASC', 'DESC') THEN
        RAISE EXCEPTION 'Sorting direction must be ASC or DESC';
    END IF;

    -- Validate date range
    IF p_start_date IS NOT NULL
        AND p_end_date IS NOT NULL
        AND p_start_date > p_end_date THEN
            RAISE EXCEPTION 'Start date cannot be later than end date';
        END IF;

    IF p_sort_by IS NULL OR p_sort_by NOT IN (
        'total_sales',
        'total_orders',
        'total_quantity',
        'latest_order_date',
        'group_value'
    ) THEN
        RAISE EXCEPTION 'Invalid sorting option';
    END IF;

    RETURN QUERY

    WITH base_data AS (
        SELECT
            so.id AS order_id,
            so.order_datetime,
            so.status,

            m.id AS member_id,
            m.username,
            m.gender,

            p.id AS product_id,
            p.name AS product_name,
            p.product_type,

            soi.quantity,
            p.unit_price,

            CASE 
                WHEN EXTRACT(YEAR FROM AGE(so.order_datetime::DATE, m.dob)) < 20
                    THEN 'Under 20'
                WHEN EXTRACT(YEAR FROM AGE(so.order_datetime::DATE, m.dob)) BETWEEN 20 AND 29
                    THEN '20-29'
                WHEN EXTRACT(YEAR FROM AGE(so.order_datetime::DATE, m.dob)) BETWEEN 30 AND 39
                    THEN '30-39'
                WHEN EXTRACT(YEAR FROM AGE(so.order_datetime::DATE, m.dob)) BETWEEN 40 AND 49
                    THEN '40-49'
                ELSE '50+'
            END AS age_group

            FROM sale_order so
            JOIN member m
                ON so.member_id = m.id
            JOIN sale_order_item soi
                ON so.id = soi.sale_order_id
            JOIN product p
                ON soi.product_id = p.id

            WHERE 
                (p_start_date IS NULL OR so.order_datetime::DATE >= p_start_date)
                AND (p_end_date IS NULL OR so.order_datetime::DATE <= p_end_date)
                AND (p_gender IS NULL OR m.gender = p_gender)
                AND (p_product_type IS NULL OR p.product_type = p_product_type)
                AND (p_status IS NULL OR so.status = p_status)
    ),
    filtered_data AS (
        SELECT *
        FROM base_data
        WHERE
            p_age_group IS NULL
            OR age_group = p_age_group
    ),

    grouped_data AS (
        SELECT
            CASE
                WHEN p_group_by = 'order'
                    THEN order_id::TEXT

                WHEN p_group_by = 'product'
                    THEN product_id::TEXT || ' - ' || product_name

                WHEN p_group_by = 'gender'
                    THEN gender::TEXT

                WHEN p_group_by = 'product_type'
                    THEN COALESCE(product_type, 'Unspecified')

                WHEN p_group_by = 'age_group'
                    THEN age_group

                WHEN p_group_by = 'member'
                    THEN member_id::TEXT || ' - ' || username
            END AS group_value,

            COUNT(DISTINCT order_id)::BIGINT AS total_orders,

            SUM(quantity)::NUMERIC AS total_quantity,

            SUM(quantity * unit_price)::NUMERIC AS total_sales,

            (
                SUM(quantity * unit_price)
                / NULLIF(COUNT(DISTINCT order_id), 0)
            )::NUMERIC AS average_order_value,

            MAX(order_datetime)::TIMESTAMP WITHOUT TIME ZONE
                AS latest_order_date

        FROM filtered_data

        GROUP BY
            CASE
                WHEN p_group_by = 'order'
                    THEN order_id::TEXT

                WHEN p_group_by = 'product'
                    THEN product_id::TEXT || ' - ' || product_name

                WHEN p_group_by = 'gender'
                    THEN gender::TEXT

                WHEN p_group_by = 'product_type'
                    THEN COALESCE(product_type, 'Unspecified')

                WHEN p_group_by = 'age_group'
                    THEN age_group

                WHEN p_group_by = 'member'
                    THEN member_id::TEXT || ' - ' || username
            END
    )

    SELECT
        g.group_value,
        g.total_orders,
        g.total_quantity,
        g.total_sales,
        g.average_order_value,
        g.latest_order_date

    FROM grouped_data g

    ORDER BY
        CASE WHEN p_sort_by = 'total_sales'
                  AND UPPER(p_sort_direction) = 'ASC'
             THEN g.total_sales END ASC,

        CASE WHEN p_sort_by = 'total_sales'
                  AND UPPER(p_sort_direction) = 'DESC'
             THEN g.total_sales END DESC,

        CASE WHEN p_sort_by = 'total_orders'
                  AND UPPER(p_sort_direction) = 'ASC'
             THEN g.total_orders END ASC,

        CASE WHEN p_sort_by = 'total_orders'
                  AND UPPER(p_sort_direction) = 'DESC'
             THEN g.total_orders END DESC,

        CASE WHEN p_sort_by = 'total_quantity'
                  AND UPPER(p_sort_direction) = 'ASC'
             THEN g.total_quantity END ASC,

        CASE WHEN p_sort_by = 'total_quantity'
                  AND UPPER(p_sort_direction) = 'DESC'
             THEN g.total_quantity END DESC,

        CASE WHEN p_sort_by = 'latest_order_date'
                  AND UPPER(p_sort_direction) = 'ASC'
             THEN g.latest_order_date END ASC,

        CASE WHEN p_sort_by = 'latest_order_date'
                  AND UPPER(p_sort_direction) = 'DESC'
             THEN g.latest_order_date END DESC,

        CASE WHEN p_sort_by = 'group_value'
                  AND UPPER(p_sort_direction) = 'ASC'
             THEN g.group_value END ASC,

        CASE WHEN p_sort_by = 'group_value'
                  AND UPPER(p_sort_direction) = 'DESC'
             THEN g.group_value END DESC;

END;
$$
LANGUAGE plpgsql;