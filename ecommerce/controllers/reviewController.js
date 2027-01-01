const reviewModel = require("../models/reviewModel");

// Create a review
const createReview = async (req, res) => {
  try {
    const memberId = req.user.id;
    const { productId, rating, reviewText } = req.body;

    await reviewModel.createReview(
      memberId,
      productId,
      rating,
      reviewText
    );

    res.status(201).json({
      message: "Review created successfully."
    });
  } catch (error) {
    handleError(res, error);
  }
};

// Retrieve all reviews belonging to the member
const getReviews = async (req, res) => {
  try {
    const memberId = req.user.id;

    const reviews = await reviewModel.getReviews(memberId);

    res.status(200).json(reviews);
  } catch (error) {
    handleError(res, error);
  }
};

// Update a review
const updateReview = async (req, res) => {
  try {
    const memberId = req.user.id;
    const reviewId = req.params.id;
    const { rating, reviewText } = req.body;

    await reviewModel.updateReview(
      reviewId,
      memberId,
      rating,
      reviewText
    );

    res.status(200).json({
      message: "Review updated successfully."
    });
  } catch (error) {
    handleError(res, error);
  }
};

// Delete a review
const deleteReview = async (req, res) => {
  try {
    const memberId = req.user.id;
    const reviewId = req.params.id;

    await reviewModel.deleteReview(reviewId, memberId);

    res.status(200).json({
      message: "Review deleted successfully."
    });
  } catch (error) {
    handleError(res, error);
  }
};

// Handle database errors
const handleError = (res, error) => {
  console.error(error);

  if (error.code === "P0001") {
    return res.status(400).json({
      message: error.message
    });
  }

  return res.status(500).json({
    message: "An unexpected database error occurred."
  });
};

module.exports = {createReview, getReviews, updateReview, deleteReview};
