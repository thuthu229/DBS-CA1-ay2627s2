// TODO: Implement the code for the review update functionality

document.addEventListener("DOMContentLoaded", () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    // Retrieve the selected review
    const reviewId = localStorage.getItem("selectedReviewId");
    const productName = localStorage.getItem("selectedProductName");
    const rating = localStorage.getItem("selectedRating");
    const reviewText = localStorage.getItem("selectedReviewText");

    if (!reviewId) {
        showMessage(
            "Please select a review from the My Reviews page.",
            "error"
        );

        document.getElementById("submitBtn").disabled = true;
        return;
    }

    // Populate the existing review details
    document.getElementById("reviewId").value = reviewId;
    document.getElementById("productName").value = productName || "";
    document.getElementById("rating").value = rating || "";
    document.getElementById("reviewText").value = reviewText || "";

    document.getElementById("updateReviewForm")
        .addEventListener("submit", updateReview);
});

// Update the selected review
async function updateReview(event) {
    event.preventDefault();

    const token = localStorage.getItem("token");
    const reviewId = document.getElementById("reviewId").value;

    const ratingValue = document.getElementById("rating").value;
    const rating = ratingValue === "" ? null : Number(ratingValue);

    const reviewText = document.getElementById("reviewText").value;
    const submitBtn = document.getElementById("submitBtn");

    submitBtn.disabled = true;

    try {
        const response = await fetch(`/api/reviews/${reviewId}`, {
            method: "PUT",
            headers: {
                "Content-Type": "application/json",
                Authorization: `Bearer ${token}`
            },
            body: JSON.stringify({
                rating,
                reviewText
            })
        });

        const data = await response.json();

        if (response.ok) {
            showMessage(data.message, "success");

            // Update locally stored review details
            localStorage.setItem("selectedRating", rating);
            localStorage.setItem("selectedReviewText", reviewText);

        } else {
            showMessage(
                data.message || "Failed to update review.",
                "error"
            );
        }

    } catch (error) {
        console.error(error);
        showMessage("Unable to connect to the server.", "error");

    } finally {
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
