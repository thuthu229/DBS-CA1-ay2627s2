
const commentModel = require("../models/commentModel");

// Create a comment or reply
const createComment = async (req, res) => {
    try {
        const memberId = req.user.id;

        const {
            reviewId,
            parentCommentId,
            commentText
        } = req.body;

        await commentModel.createComment(
            reviewId,
            memberId,
            parentCommentId ?? null,
            commentText
        );

        res.status(201).json({
            message: "Comment created successfully."
        });

    } catch (error) {
        handleError(res, error);
    }
};

// Retrieve all comments belonging to a review
const getComments = async (req, res) => {
    try {
        const reviewId = req.params.reviewId;

        const comments = await commentModel.getComments(reviewId);

        res.status(200).json(comments);

    } catch (error) {
        handleError(res, error);
    }
};

// Delete a comment
const deleteComment = async (req, res) => {
    try {
        const memberId = req.user.id;
        const commentId = req.params.id;

        await commentModel.deleteComment(
            commentId,
            memberId
        );

        res.status(200).json({
            message: "Comment deleted successfully."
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

module.exports = {createComment, getComments, deleteComment};
