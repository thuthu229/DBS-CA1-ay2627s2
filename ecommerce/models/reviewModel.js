const { query } = require("../config/database");

// Create a review
const createReview = async (memberId, productId, rating, reviewText) => {
  await query(
    "CALL public.create_review($1, $2, $3, $4)",
    [memberId, productId, rating, reviewText]
  );
};

// Retrieve reviews belonging to a member
const getReviews = async (memberId) => {
  const result = await query(
    "SELECT * FROM public.get_reviews($1)",
    [memberId]
  );

  return result.rows;
};

// Update a review
const updateReview = async (reviewId, memberId, rating, reviewText) => {
  await query(
    "CALL public.update_review($1, $2, $3, $4)",
    [reviewId, memberId, rating, reviewText]
  );
};

// Delete a review
const deleteReview = async (reviewId, memberId) => {
  await query(
    "CALL public.delete_review($1, $2)",
    [reviewId, memberId]
  );
};

module.exports = {
  createReview,
  getReviews,
  updateReview,
  deleteReview
};
