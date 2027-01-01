// TODO: Implement the necessary code for create review functionality

document.addEventListener("DOMContentLoaded", () => {
    const token = localStorage.getItem("token");

    if (!token) {
        window.location.href = "/auth/login";
        return;
    }

    const username = localStorage.getItem("username") || "User";
    document.getElementById("navUsername").textContent = username;

    // Retrieve the selected product
    const productId = localStorage.getItem("selectedProductId");
    const productName = localStorage.getItem("selectedProductName");

    if (!productId) {
        showMessage(
            "Please select a product from the product page.",
            "error"
        );

        document.getElementById("submitBtn").disabled = true;
        return;
    }

    document.getElementById("productId").value = productId;
    document.getElementById("productName").value = productName || "";

    document.getElementById("reviewForm")
        .addEventListener("submit", createReview);
});

// Submit a new review
async function createReview(event) {
    event.preventDefault();

    const token = localStorage.getItem("token");
    const productId = Number(
        document.getElementById("productId").value
    );

    const ratingValue = document.getElementById("rating").value;
    const rating = ratingValue === "" ? null : Number(ratingValue);

    const reviewText = document.getElementById("reviewText").value;
    const submitBtn = document.getElementById("submitBtn");

    submitBtn.disabled = true;

    try {
        const response = await fetch("/api/reviews", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                Authorization: `Bearer ${token}`
            },
            body: JSON.stringify({
                productId,
                rating,
                reviewText
            })
        });

        const data = await response.json();

        if (response.ok) {
            showMessage(data.message, "success");

            document.getElementById("rating").value = "";
            document.getElementById("reviewText").value = "";
        } else {
            showMessage(
                data.message || "Failed to create review.",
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
