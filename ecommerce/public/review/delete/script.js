// TODO: Implement the code to delete a review and its associated comments

document.addEventListener("DOMContentLoaded", () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    // Retrieve selected review details
    const reviewId = localStorage.getItem("selectedReviewId");
    const productName = localStorage.getItem("selectedProductName");
    const rating = localStorage.getItem("selectedRating");
    const reviewText = localStorage.getItem("selectedReviewText");

    if (!reviewId || reviewId === "undefined") {
        showMessage(
            "Please select a review from the My Reviews page.",
            "error"
        );

        document.getElementById("submitBtn").disabled = true;
        return;
    }

    // Display existing review details
    document.getElementById("reviewId").value = reviewId;
    document.getElementById("productName").value = productName || "";
    document.getElementById("rating").value = `${rating}/5`;
    document.getElementById("reviewText").value = reviewText || "";

    document.getElementById("deleteReviewForm")
        .addEventListener("submit", deleteReview);
});

// Delete the selected review
async function deleteReview(event) {
    event.preventDefault();

    const token = localStorage.getItem("token");
    const reviewId = document.getElementById("reviewId").value;
    const submitBtn = document.getElementById("submitBtn");

    const confirmed = window.confirm(
        "Are you sure you want to delete this review and all its comments?"
    );

    if (!confirmed) {
        return;
    }

    submitBtn.disabled = true;

    try {
        const response = await fetch(`/api/reviews/${reviewId}`, {
            method: "DELETE",
            headers: {
                Authorization: `Bearer ${token}`
            }
        });

        const data = await response.json();

        if (response.ok) {
            showMessage(data.message, "success");

            // Remove the deleted review details
            localStorage.removeItem("selectedReviewId");
            localStorage.removeItem("selectedProductId");
            localStorage.removeItem("selectedProductName");
            localStorage.removeItem("selectedRating");
            localStorage.removeItem("selectedReviewText");

            // Clear the deleted review from the form
            document.getElementById("reviewId").value = "";
            document.getElementById("productName").value = "";
            document.getElementById("rating").value = "";
            document.getElementById("reviewText").value = "";

        } else {
            showMessage(
                data.message || "Failed to delete review.",
                "error"
            );

            submitBtn.disabled = false;
        }

    } catch (error) {
        console.error(error);
        showMessage("Unable to connect to the server.", "error");

        submitBtn.disabled = false;
    }
}

// Display success or error messages
function showMessage(message, type) {
    const messageElement = document.getElementById("message");

    messageElement.textContent = message;
    messageElement.className = `message ${type}`;
}

// Log out the current member
function logout() {
    localStorage.clear();
    window.location.href = "/auth/login";
}
