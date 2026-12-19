
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Checkout - Product Management</title>

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body>

<nav class="navbar navbar-dark bg-dark px-4">
    <a class="navbar-brand" href="/dashboard">Product Management</a>

    <div>
        <a href="/products" class="btn btn-outline-light me-2">Products</a>
        <a href="/cart" class="btn btn-outline-light me-2">My Cart</a>
        <a href="/dashboard" class="btn btn-outline-light">Dashboard</a>
    </div>
</nav>

<div class="container mt-5">

    <h2 class="mb-4">Checkout</h2>

    <div id="message"></div>

    <div id="checkoutContent">

        <div class="card shadow-sm mb-4">
            <div class="card-header bg-dark text-white">
                Delivery Address
            </div>

            <div class="card-body">
                <div id="addressList">Loading addresses...</div>

                <a href="/addresses" class="btn btn-outline-primary mt-3">
                    Manage Addresses
                </a>
            </div>
        </div>

        <div class="card shadow-sm mb-4">
            <div class="card-header bg-dark text-white">
                Order Summary
            </div>

            <div class="card-body">
                <div class="table-responsive">
                    <table class="table table-bordered">
                        <thead>
                            <tr>
                                <th>Product</th>
                                <th>Price</th>
                                <th>Quantity</th>
                                <th>Subtotal</th>
                            </tr>
                        </thead>

                        <tbody id="cartBody">
                            <tr>
                                <td colspan="4">Loading cart...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <h4 class="text-end">
                    Total: ₹<span id="totalAmount">0.00</span>
                </h4>
            </div>
        </div>

        <div class="text-end mb-5">
            <button id="placeOrderButton"
                    class="btn btn-success btn-lg"
                    onclick="placeOrder()">
                Place Order
            </button>
        </div>

    </div>

    <div id="orderConfirmation" style="display:none">

        <div class="card shadow-sm">
            <div class="card-body text-center p-5">

                <h2 class="text-success mb-3">
                    Order Placed Successfully!
                </h2>

                <p>Your order has been placed successfully.</p>

                <h5>
                    Order ID: <span id="confirmedOrderId"></span>
                </h5>

                <h5>
                    Total: ₹<span id="confirmedTotal"></span>
                </h5>

                <p>
                    Status:
                    <span id="confirmedStatus" class="badge bg-success"></span>
                </p>

                <a href="/dashboard" class="btn btn-primary mt-3">
                    Go to Dashboard
                </a>

                <a href="/products" class="btn btn-outline-primary mt-3">
                    Continue Shopping
                </a>

            </div>
        </div>

    </div>

</div>

<script>

const contextPath = '${pageContext.request.contextPath}';

const csrfToken =
    document.querySelector('meta[name="_csrf"]').content;

const csrfHeader =
    document.querySelector('meta[name="_csrf_header"]').content;

let selectedAddressId = null;
let cartData = null;

function showMessage(message, type) {
    const container = document.getElementById("message");
    container.textContent = message;
    container.className = "alert alert-" + type;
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

    return response.json();
}

async function loadAddresses() {

    const container = document.getElementById("addressList");

    try {

        const addresses =
            await apiRequest("/api/user/addresses", "GET");

        container.innerHTML = "";

        if (!addresses || addresses.length === 0) {

            container.textContent =
                "No saved addresses. Please add an address before checkout.";

            document.getElementById("placeOrderButton").disabled = true;
            return;
        }

        addresses.forEach(address => {

            const wrapper = document.createElement("div");
            wrapper.className = "border rounded p-3 mb-3";

            const radio = document.createElement("input");
            radio.type = "radio";
            radio.name = "deliveryAddress";
            radio.value = address.addressId;
            radio.className = "form-check-input me-2";

            const label = document.createElement("label");
            label.className = "form-check-label";

            const details = document.createElement("span");

            details.textContent =
                address.addressLine + ", " +
                address.city + ", " +
                address.state + " - " +
                address.pincode + ", " +
                address.country;

            label.appendChild(details);

            if (address.defaultAddress) {
                const badge = document.createElement("span");
                badge.className = "badge bg-success ms-2";
                badge.textContent = "Default";
                label.appendChild(badge);
            }

            radio.addEventListener("change", function() {
                selectedAddressId = Number(this.value);
            });

            wrapper.append(radio, label);
            container.appendChild(wrapper);

            if (address.defaultAddress && selectedAddressId === null) {
                radio.checked = true;
                selectedAddressId = address.addressId;
            }

        });

        if (selectedAddressId === null) {
            const firstRadio =
                container.querySelector('input[name="deliveryAddress"]');

            if (firstRadio) {
                firstRadio.checked = true;
                selectedAddressId = Number(firstRadio.value);
            }
        }

    } catch (error) {
        container.textContent = error.message;
        document.getElementById("placeOrderButton").disabled = true;
    }
}

async function loadCart() {

    const tbody = document.getElementById("cartBody");

    try {

        cartData = await apiRequest("/api/user/cart", "GET");

        tbody.innerHTML = "";

        if (!cartData.items || cartData.items.length === 0) {

            tbody.innerHTML =
                '<tr><td colspan="4" class="text-center">Your cart is empty.</td></tr>';

            document.getElementById("totalAmount").textContent = "0.00";
            document.getElementById("placeOrderButton").disabled = true;
            return;
        }

        cartData.items.forEach(item => {

            const row = document.createElement("tr");

            [
                item.productName,
                "₹" + Number(item.unitPrice).toFixed(2),
                item.quantity,
                "₹" + Number(item.subtotal).toFixed(2)
            ].forEach(value => {

                const cell = document.createElement("td");
                cell.textContent = value;
                row.appendChild(cell);

            });

            tbody.appendChild(row);

        });

        document.getElementById("totalAmount").textContent =
            Number(cartData.totalAmount).toFixed(2);

    } catch (error) {

        tbody.innerHTML = "";
        const row = document.createElement("tr");
        const cell = document.createElement("td");
        cell.colSpan = 4;
        cell.textContent = error.message;
        row.appendChild(cell);
        tbody.appendChild(row);

        document.getElementById("placeOrderButton").disabled = true;
    }
}

async function placeOrder() {

    if (!selectedAddressId) {
        showMessage("Please select a delivery address.", "warning");
        return;
    }

    if (!cartData || !cartData.items || cartData.items.length === 0) {
        showMessage("Your cart is empty.", "warning");
        return;
    }

    const button = document.getElementById("placeOrderButton");

    button.disabled = true;
    button.textContent = "Processing...";

    try {

        const order = await apiRequest(
            "/api/user/orders/checkout",
            "POST",
            {
                addressId: selectedAddressId
            }
        );

        document.getElementById("checkoutContent").style.display = "none";
        document.getElementById("orderConfirmation").style.display = "block";

        document.getElementById("confirmedOrderId").textContent =
            order.orderId;

        document.getElementById("confirmedTotal").textContent =
            Number(order.totalAmount).toFixed(2);

        document.getElementById("confirmedStatus").textContent =
            order.orderStatus;

    } catch (error) {

        showMessage(error.message, "danger");

        button.disabled = false;
        button.textContent = "Place Order";
    }
}

async function initializeCheckout() {
    await loadAddresses();
    await loadCart();
}

initializeCheckout();

</script>

</body>
</html>
