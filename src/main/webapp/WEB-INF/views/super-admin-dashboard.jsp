 <%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Super Admin Dashboard - JForce</title>
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f5f7fb; }
        .dashboard-container { margin-top: 40px; }
        .card { border: none; border-radius: 12px; }
    </style>
</head>
<body>

<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="/super-admin/dashboard">JForce Super Admin</a>
        <form action="/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
            <button type="submit" class="btn btn-danger btn-sm">Logout</button>
        </form>
    </div>
</nav>

<div class="container dashboard-container">

    <h2>Super Admin Dashboard</h2>
    <p class="text-muted">Welcome, ${fullName}</p>

    <div class="row g-4 mt-2">

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Users</h5>
                    <p>View users, update roles and manage account status.</p>
                    <a href="/super-admin/users" class="btn btn-primary">
                        Manage Users
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Categories</h5>
                    <p>Create, update, activate and deactivate categories.</p>
					<a href="/admin/categories" class="btn btn-warning">
					    Manage Categories
					</a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Products</h5>
                    <p>Manage products, prices and inventory.</p>
                    <a href="/admin/products" class="btn btn-success">
                        Manage Products
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Inventory</h5>
                    <p>Update available product quantities.</p>
                    <a href="/admin/inventory" class="btn btn-info">
                        Manage Inventory
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>View All Orders</h5>
                    <p>View customer orders across the application.</p>
                    <a href="/super-admin/orders" class="btn btn-dark">
                        View Orders
                    </a>
                </div>
            </div>
        </div>

    </div>
</div>

</body>
</html>