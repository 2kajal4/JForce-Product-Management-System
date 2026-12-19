 <%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>All Orders - JForce</title>

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <style>
        body { background: #f5f7fb; }
        .container { margin-top: 35px; }
        .card { border: none; border-radius: 12px; }
        .order-items { min-width: 220px; }
    </style>
</head>
<body>

<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="/super-admin/dashboard">
            JForce Super Admin
        </a>

        <div class="d-flex gap-2">
            <a href="/super-admin/dashboard" class="btn btn-outline-light btn-sm">
                Dashboard
            </a>

            <form action="/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <button type="submit" class="btn btn-danger btn-sm">Logout</button>
            </form>
        </div>
    </div>
</nav>

<div class="container">

    <h2 class="mb-4">All Customer Orders</h2>

    <div id="message"></div>

    <div class="card shadow-sm">
        <div class="card-body">

            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5>Order History</h5>
                <button class="btn btn-primary btn-sm" id="refreshButton">
                    Refresh Orders
                </button>
            </div>

            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle">

                    <thead class="table-dark">
                        <tr>
                            <th>Order ID</th>
                            <th>Order Date</th>
                            <th>Total Amount</th>
                            <th>Status</th>
                            <th>Delivery Address</th>
                            <th>Order Items</th>
                        </tr>
                    </thead>

                    <tbody id="orderTable">
                        <tr>
                            <td colspan="6" class="text-center">
                                Loading orders...
                            </td>
                        </tr>
                    </tbody>

                </table>
            </div>

        </div>
    </div>

</div>

<script>

const orderApi = "/api/super-admin/orders";

const csrfToken =
    document.querySelector('meta[name="_csrf"]').content;

const csrfHeader =
    document.querySelector('meta[name="_csrf_header"]').content;


async function loadOrders() {

    const table = document.getElementById("orderTable");

    table.innerHTML =
        '<tr><td colspan="6" class="text-center">Loading orders...</td></tr>';

    try {

        const response = await fetch(orderApi, {
            method: "GET",
            headers: {
                [csrfHeader]: csrfToken
            }
        });

        if (!response.ok) {
            throw new Error(await response.text() || "Unable to fetch orders");
        }

        const orders = await response.json();

        table.innerHTML = "";

        if (!orders || orders.length === 0) {

            table.innerHTML =
                '<tr><td colspan="6" class="text-center">No orders found.</td></tr>';

            return;
        }

        orders.forEach(order => {

            const row = document.createElement("tr");

            const idCell = document.createElement("td");
            idCell.textContent = order.orderId;

            const dateCell = document.createElement("td");
            dateCell.textContent = order.orderDate
                ? new Date(order.orderDate).toLocaleString()
                : "-";

            const amountCell = document.createElement("td");
            amountCell.textContent =
                "₹" + Number(order.totalAmount).toLocaleString("en-IN");

            const statusCell = document.createElement("td");

            const statusBadge = document.createElement("span");
            statusBadge.className = "badge bg-success";
            statusBadge.textContent = order.orderStatus || "-";

            statusCell.appendChild(statusBadge);

            const addressCell = document.createElement("td");

            const address = order.deliveryAddress;

            if (address) {
                addressCell.textContent = [
                    address.addressLine,
                    address.city,
                    address.state,
                    address.pincode,
                    address.country
                ].filter(Boolean).join(", ");
            } else {
                addressCell.textContent = "-";
            }

            const itemsCell = document.createElement("td");
            itemsCell.className = "order-items";

            if (order.items && order.items.length > 0) {

                order.items.forEach(item => {

                    const itemDiv = document.createElement("div");

                    itemDiv.className = "mb-2";

                    itemDiv.textContent =
                        (item.productName || "Product") +
                        " | Qty: " + item.quantity +
                        " | Price: ₹" +
                        Number(item.unitPrice).toLocaleString("en-IN");

                    itemsCell.appendChild(itemDiv);

                });

            } else {

                itemsCell.textContent = "No items";

            }

            row.appendChild(idCell);
            row.appendChild(dateCell);
            row.appendChild(amountCell);
            row.appendChild(statusCell);
            row.appendChild(addressCell);
            row.appendChild(itemsCell);

            table.appendChild(row);

        });

    } catch (error) {

        table.innerHTML =
            '<tr><td colspan="6" class="text-center text-danger">Unable to load orders.</td></tr>';

        const messageBox = document.getElementById("message");
        messageBox.textContent = error.message;
        messageBox.className = "alert alert-danger";

    }

}

document.getElementById("refreshButton")
    .addEventListener("click", loadOrders);

loadOrders();

</script>

</body>
</html>