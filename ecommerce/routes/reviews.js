
const express = require("express");
const router = express.Router();

const reviewController = require("../controllers/reviewController");
const { verifyToken } = require("../middleware/auth");

// Create a review
router.post("/", verifyToken, reviewController.createReview);

// Retrieve all reviews belonging to the member
router.get("/", verifyToken, reviewController.getReviews);

// Update a review
router.put("/:id", verifyToken, reviewController.updateReview);

// Delete a review
router.delete("/:id", verifyToken, reviewController.deleteReview);

module.exports = router;
