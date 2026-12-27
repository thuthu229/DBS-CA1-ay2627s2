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
    p_product_id INTEGER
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
    -- Check whether the product exists
    IF NOT EXISTS (
        SELECT 1
        FROM product p
        WHERE p.id = p_product_id
    ) THEN
        RAISE EXCEPTION 'Product does not exist';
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
    WHERE r.product_id = p_product_id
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
BEGIN
    -- Validate comment text
    IF p_comoment_text IS NULL OR TRIM(p_comment_text) = '' THEN
        RAISE EXCEPTION 'Comment cannot be empty';
    END IF;

    -- Check whether the review exists
    IF NOT EXISTS (
        SELECT 1
        FROM review
        WHERE id = p_review_id 
    ) THEN
        RAISE EXCEPTION 'Review does not exist';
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
    IF NOT EXIST (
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