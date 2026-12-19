```jsp
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>

<head>
    <meta charset="UTF-8">
    <title>My Orders - JForce</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet" href="/css/style.css">

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
</head>

<body>

<div class="container mt-5">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2>My Orders</h2>
        <a href="/dashboard" class="btn btn-outline-secondary">
            Dashboard
        </a>
    </div>

    <div id="ordersContainer">
        <p>Loading your orders...</p>
    </div>

</div>

<script>

const csrfToken = document.querySelector('meta[name="_csrf"]').content;
const csrfHeader = document.querySelector('meta[name="_csrf_header"]').content;

async function loadOrders() {

    const container = document.getElementById("ordersContainer");

    try {

        const response = await fetch("/api/user/orders");

        if (!response.ok) {
            throw new Error("Unable to load orders.");
        }

        const orders = await response.json();

        if (!orders || orders.length === 0) {

            container.innerHTML = `
                <div class="alert alert-info">
                    You haven't placed any orders yet.
                    <a href="/products">Browse products</a>
                </div>`;

            return;
        }

        container.innerHTML = orders.map(order => `

            <div class="card mb-4 shadow-sm">

                <div class="card-body">

                    <div class="d-flex justify-content-between flex-wrap">

                        <h5>Order #\${order.orderId}</h5>

                        <span class="badge bg-primary">
                            \${order.orderStatus}
                        </span>

                    </div>

                    <p class="text-muted">
                        Date: \${new Date(order.orderDate).toLocaleString()}
                    </p>

                    <h6>Products</h6>

                    <ul>

                        \${(order.items || []).map(item => `

                            <li>
                                \${item.productName} -
                                Quantity: \${item.quantity} -
                                Subtotal: ₹\${item.subtotal}
                            </li>

                        `).join("")}

                    </ul>

                    <h6>Delivery Address</h6>

                    <p>

                        \${order.deliveryAddress.addressLine},
                        \${order.deliveryAddress.city},
                        \${order.deliveryAddress.state},
                        \${order.deliveryAddress.pincode},
                        \${order.deliveryAddress.country}

                    </p>

                    <h5>
                        Total: ₹\${order.totalAmount}
                    </h5>

                </div>

            </div>

        `).join("");

    } catch (error) {

        container.innerHTML = `
            <div class="alert alert-danger">
                \${error.message}
            </div>`;

    }

}

loadOrders();

</script>

</body>
</html>
```