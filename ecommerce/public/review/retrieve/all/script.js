// TODO: Implement the necessary code to retrieve and
// display all reviews for a product, along with their comments.

document.addEventListener("DOMContentLoaded", () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    retrieveReviews();
});

// Retrieve all reviews belonging to the logged-in member
async function retrieveReviews() {
    const token = localStorage.getItem("token");

    try {
        const response = await fetch("/api/reviews", {
            method: "GET",
            headers: {
                Authorization: `Bearer ${token}`
            }
        });

        const reviews = await response.json();

        if (!response.ok) {
            showMessage(
                reviews.message || "Failed to retrieve reviews.",
                "error"
            );
            return;
        }

        // Retrieve product information
        const productResponse = await fetch(
            "/api/product/retrieve/all",
            {
                headers: {
                    Authorization: `Bearer ${token}`
                }
            }
        );

        const productData = await productResponse.json();

        if (!productResponse.ok) {
            showMessage("Failed to retrieve product information.", "error");
            return;
        }

        displayReviews(reviews, productData.products);

    } catch (error) {
        console.error(error);
        showMessage("Unable to connect to the server.", "error");
    }
}

// Display the retrieved reviews
function displayReviews(reviews, products) {
    const reviewList = document.getElementById("reviewList");

    reviewList.replaceChildren();

    if (reviews.length === 0) {
        const emptyMessage = document.createElement("div");
        emptyMessage.className = "empty-state";
        emptyMessage.textContent = "You have not written any reviews yet.";

        reviewList.appendChild(emptyMessage);
        return;
    }

    reviews.forEach(review => {
        const product = products.find(
            p => Number(p.id) === Number(review.productId)
        );

        const card = document.createElement("div");
        card.className = "review-card";

        // Product name
        const productName = document.createElement("h2");
        productName.textContent = product
            ? product.name
            : `Product #${review.productId}`;

        // Star rating
        const rating = document.createElement("div");
        rating.className = "rating";
        rating.textContent =
            "★".repeat(review.rating) +
            "☆".repeat(5 - review.rating) +
            ` (${review.rating}/5)`;

        // Review text
        const reviewText = document.createElement("p");
        reviewText.className = "review-text";
        reviewText.textContent = review.reviewText;

        // Action buttons
        const actions = document.createElement("div");
        actions.className = "review-actions";

        const updateButton = document.createElement("button");
        updateButton.className = "btn-update";
        updateButton.textContent = "Update";

        updateButton.addEventListener("click", () => {
            selectReview(review, product, "update");
        });

        const deleteButton = document.createElement("button");
        deleteButton.className = "btn-delete";
        deleteButton.textContent = "Delete";

        deleteButton.addEventListener("click", () => {
            selectReview(review, product, "delete");
        });

        actions.append(updateButton, deleteButton);

        card.append(
            productName,
            rating,
            reviewText,
            actions
        );

        reviewList.appendChild(card);
    });
}

// Save the selected review before redirecting
function selectReview(review, product, action) {
    localStorage.setItem("selectedReviewId", review.reviewId);
    localStorage.setItem("selectedProductId", review.productId);

    localStorage.setItem(
        "selectedProductName",
        product ? product.name : `Product #${review.productId}`
    );

    localStorage.setItem("selectedRating", review.rating);
    localStorage.setItem("selectedReviewText", review.reviewText);

    window.location.href = `/review/${action}`;
}

// Display error or success messages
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

