```jsp
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - JForce</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet" href="/css/style.css">
</head>

<body>

<nav class="navbar navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="/admin/dashboard">
            JForce Admin
        </a>

        <form action="/logout" method="post">
            <input type="hidden" name="${_csrf.parameterName}"
                   value="${_csrf.token}">
            <button class="btn btn-outline-light" type="submit">
                Logout
            </button>
        </form>
    </div>
</nav>

<div class="container mt-5">

    <h2>Welcome, ${fullName}</h2>
    <p class="text-muted">${email} | ${role}</p>

    <hr>

    <h4 class="mb-4">Admin Control Panel</h4>

    <div class="row g-4">

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Products</h5>
                    <p>View and manage existing products.</p>
                    <a href="/admin/products"
                       class="btn btn-primary">
                        View Products
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Add Product</h5>
                    <p>Add new products to the store.</p>
                    <a href="/admin/products"
                       class="btn btn-success">
                        Add Product
                    </a>
                </div>
            </div>
        </div>

		<div class="col-md-4">

		    <div class="card shadow-sm h-100">

		        <div class="card-body">

		            <h5>Manage Inventory</h5>
		            <p>Update available product quantities.</p>
		            <a href="/admin/inventory"
		               class="btn btn-warning">
		                Manage Inventory
		            </a>
		        </div>
		    </div>
		</div>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">
                <div class="card-body">
                    <h5>Manage Categories</h5>
                    <p>Create and manage product categories.</p>
					<a href="/admin/categories" class="btn btn-primary">
					    Manage Categories
					</a>
                </div>
            </div>
        </div>

    </div>

    <div class="mt-4">
        <a href="/dashboard" class="btn btn-outline-secondary">
            Back to User Dashboard
        </a>
    </div>

</div>

</body>
</html>
```