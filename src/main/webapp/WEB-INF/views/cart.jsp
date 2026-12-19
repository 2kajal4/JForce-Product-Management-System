
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Shopping Cart</title>

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar navbar-dark bg-dark px-4">
    <a class="navbar-brand" href="/dashboard">Product Management</a>
    <div>
        <a href="/products" class="btn btn-outline-light me-2">Products</a>
        <a href="/dashboard" class="btn btn-outline-light">Dashboard</a>
    </div>
</nav>

<div class="container mt-5">

    <h2 class="mb-4">My Shopping Cart</h2>

    <div id="message"></div>

    <div class="d-flex justify-content-between mb-3">
        <h5>Cart Items</h5>
        <button class="btn btn-outline-danger btn-sm"
                onclick="clearCart()">Clear Cart</button>
    </div>

    <div class="table-responsive">
        <table class="table table-bordered table-hover align-middle">
            <thead class="table-dark">
                <tr>
                    <th>Product</th>
                    <th>Price</th>
                    <th>Quantity</th>
                    <th>Subtotal</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody id="cartBody">
                <tr>
                    <td colspan="5" class="text-center">Loading cart...</td>
                </tr>
            </tbody>
        </table>
    </div>

    <div class="text-end mt-4">
        <h4>Total: ₹<span id="cartTotal">0.00</span></h4>
		<a href="/checkout" class="btn btn-primary mt-2">
		    Proceed to Checkout
		</a>
    </div>

</div>

<script>
const contextPath = '${pageContext.request.contextPath}';
const csrfToken = document.querySelector('meta[name="_csrf"]').content;
const csrfHeader = document.querySelector('meta[name="_csrf_header"]').content;

function showMessage(message, type) {
    document.getElementById("message").innerHTML =
        `<div class="alert alert-${type}">${message}</div>`;
}

async function apiRequest(url, method, body = null) {
    const headers = {
        [csrfHeader]: csrfToken
    };

    if (body !== null) {
        headers["Content-Type"] = "application/json";
    }

    const response = await fetch(contextPath + url, {
        method: method,
        headers: headers,
        body: body === null ? null : JSON.stringify(body)
    });

    if (!response.ok) {
        let error = {};
        try {
            error = await response.json();
        } catch (e) {}
        throw new Error(error.message || "Request failed.");
    }

    if (response.status === 204) return null;

    const contentType = response.headers.get("content-type") || "";
    return contentType.includes("application/json")
        ? response.json()
        : response.text();
}

async function loadCart() {
    const tbody = document.getElementById("cartBody");

    try {
        const cart = await apiRequest("/api/user/cart", "GET");

        tbody.innerHTML = "";

        if (!cart.items || cart.items.length === 0) {
            tbody.innerHTML =
                '<tr><td colspan="5" class="text-center">Your cart is empty.</td></tr>';
            document.getElementById("cartTotal").textContent = "0.00";
            return;
        }

        cart.items.forEach(item => {
            const row = document.createElement("tr");

            const product = document.createElement("td");
            product.textContent = item.productName;

            const price = document.createElement("td");
           price.textContent = "₹" + Number(item.unitPrice).toFixed(2);

            const quantityCell = document.createElement("td");
            const quantityInput = document.createElement("input");
            quantityInput.type = "number";
            quantityInput.min = "1";
            quantityInput.value = item.quantity;
            quantityInput.className = "form-control";
            quantityInput.style.width = "90px";
            quantityCell.appendChild(quantityInput);

            const subtotal = document.createElement("td");
            subtotal.textContent = "₹" + Number(item.subtotal).toFixed(2);

            const action = document.createElement("td");

            const updateButton = document.createElement("button");
            updateButton.className = "btn btn-success btn-sm me-2";
            updateButton.textContent = "Update";
            updateButton.onclick = () =>
                updateItem(item.productId, quantityInput.value);

            const removeButton = document.createElement("button");
            removeButton.className = "btn btn-danger btn-sm";
            removeButton.textContent = "Remove";
            removeButton.onclick = () => removeItem(item.productId);

            action.append(updateButton, removeButton);
            row.append(product, price, quantityCell, subtotal, action);
            tbody.appendChild(row);
        });

        document.getElementById("cartTotal").textContent =
            Number(cart.totalAmount).toFixed(2);

    } catch (error) {
        tbody.innerHTML =
            '<tr><td colspan="5" class="text-center text-danger"></td></tr>';
        tbody.querySelector("td").textContent = error.message;
    }
}

async function updateItem(productId, quantity) {
    quantity = Number(quantity);

    if (!Number.isInteger(quantity) || quantity <= 0) {
        showMessage("Enter a valid quantity.", "warning");
        return;
    }

    try {
        await apiRequest(
            `/api/user/cart/items/${productId}`,
            "PUT",
            { productId: productId, quantity: quantity }
        );

        showMessage("Cart updated successfully.", "success");
        await loadCart();

    } catch (error) {
        showMessage(error.message, "danger");
    }
}

async function removeItem(productId) {
    try {
        await apiRequest(
            `/api/user/cart/items/${productId}`,
            "DELETE"
        );

        showMessage("Item removed successfully.", "success");
        await loadCart();

    } catch (error) {
        showMessage(error.message, "danger");
    }
}

async function clearCart() {
    if (!confirm("Are you sure you want to clear your cart?")) return;

    try {
        await apiRequest("/api/user/cart", "DELETE");

        showMessage("Cart cleared successfully.", "success");
        await loadCart();

    } catch (error) {
        showMessage(error.message, "danger");
    }
}

loadCart();
</script>

</body>
</html>
