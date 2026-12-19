
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <title>Dashboard - JForce Product Management</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet" href="/css/style.css">

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
</head>

<body>

<!-- Navigation Bar -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">

        <a class="navbar-brand fw-bold" href="/dashboard">
            JForce
        </a>

        <button class="navbar-toggler" type="button"
                data-bs-toggle="collapse"
                data-bs-target="#navbarMenu">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navbarMenu">

            <ul class="navbar-nav ms-auto align-items-lg-center">

                <li class="nav-item">
                    <a class="nav-link" href="/products">Products</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="/cart">Cart</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="/addresses">Addresses</a>
                </li>

                <li class="nav-item">
                    <a class="nav-link" href="/orders">My Orders</a>
                </li>

                <li class="nav-item">
                    <form action="/logout" method="post" class="d-inline">
                        <input type="hidden" name="${_csrf.parameterName}"
                               value="${_csrf.token}">

                        <button type="submit"
                                class="btn btn-danger btn-sm ms-lg-3">
                            Logout
                        </button>
                    </form>
                </li>

            </ul>
        </div>
    </div>
</nav>


<!-- Dashboard Content -->
<div class="container mt-5">

    <div class="mb-4">
        <h2>Welcome, ${fullName}!</h2>

        <p class="text-muted">
            Welcome to your JForce Product Management Dashboard.
        </p>
    </div>


    <!-- User Information -->
    <div class="card shadow-sm mb-4">
        <div class="card-body">

            <h5 class="card-title mb-3">Account Information</h5>

            <p class="mb-2">
                <strong>Name:</strong> ${fullName}
            </p>

            <p class="mb-2">
                <strong>Email:</strong> ${email}
            </p>

            <p class="mb-0">
                <strong>Role:</strong>
                <span class="badge bg-primary">${role}</span>
            </p>

        </div>
    </div>


    <!-- Dashboard Features -->
    <h4 class="mb-3">Quick Access</h4>

    <div class="row g-4">

        <!-- Products -->
        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">

                    <h5 class="card-title">Browse Products</h5>

                    <p class="card-text">
                        Explore available products and add items to your cart.
                    </p>

                    <a href="/products" class="btn btn-primary">
                        View Products
                    </a>

                </div>
            </div>
        </div>


        <!-- Cart -->
        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">

                    <h5 class="card-title">Shopping Cart</h5>

                    <p class="card-text">
                        View your cart, update quantities, or remove products.
                    </p>

                    <a href="/cart" class="btn btn-primary">
                        View Cart
                    </a>

                </div>
            </div>
        </div>


        <!-- Addresses -->
        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">

                    <h5 class="card-title">My Addresses</h5>

                    <p class="card-text">
                        Add, update, and manage your delivery addresses.
                    </p>

                    <a href="/addresses" class="btn btn-primary">
                        Manage Addresses
                    </a>

                </div>
            </div>
        </div>


        <!-- Orders -->
        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">

                    <h5 class="card-title">My Orders</h5>

                    <p class="card-text">
                        View your order history, products, and order status.
                    </p>

                    <a href="/orders" class="btn btn-primary">
                        View Orders
                    </a>

                </div>
            </div>
        </div>


        <!-- Checkout -->
        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">

                    <h5 class="card-title">Checkout</h5>

                    <p class="card-text">
                        Select your delivery address and place your order.
                    </p>

                    <a href="/checkout" class="btn btn-success">
                        Proceed to Checkout
                    </a>

                </div>
            </div>
        </div>

    </div>

</div>


<!-- Footer -->
<footer class="text-center mt-5 py-3 bg-light">
    <p class="mb-0 text-muted">
        &copy; 2026 JForce Product Management System
    </p>
</footer>


<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js">
</script>

</body>
</html>
