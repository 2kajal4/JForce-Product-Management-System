
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Inventory - JForce</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">
    <link href="/css/style.css" rel="stylesheet">

    <style>
        body {
            background: #f5f7fb;
        }

        .main-container {
            max-width: 1200px;
            margin: 35px auto;
        }

        .page-card {
            background: white;
            padding: 25px;
            border-radius: 12px;
        }

        .table th {
            background: #f0f2f5;
        }

        .stock-input {
            max-width: 130px;
        }
    </style>
</head>

<body>

<nav class="navbar navbar-dark bg-dark px-4">
    <a class="navbar-brand" href="/admin/dashboard">
        JForce Admin
    </a>

    <div>
        <a href="/admin/dashboard"
           class="btn btn-outline-light btn-sm">
            Dashboard
        </a>

        <form action="/logout" method="post" class="d-inline">
            <input type="hidden"
                   name="${_csrf.parameterName}"
                   value="${_csrf.token}">

            <button type="submit" class="btn btn-danger btn-sm">
                Logout
            </button>
        </form>
    </div>
</nav>

<div class="container main-container">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2>Inventory Management</h2>
            <p class="text-muted">
                View and update available product stock.
            </p>
        </div>

        <button class="btn btn-outline-primary"
                onclick="loadInventory()">
            Refresh
        </button>
    </div>

    <div id="messageBox" class="alert d-none"></div>

    <div class="page-card">

        <div class="row mb-3">

            <div class="col-md-6">
                <label class="form-label">Search Product</label>

                <input type="text"
                       id="searchInput"
                       class="form-control"
                       placeholder="Search by product name or ID"
                       oninput="filterProducts()">
            </div>

        </div>

        <div class="table-responsive">

            <table class="table table-bordered table-hover align-middle">

                <thead>
                    <tr>
                        <th>Product ID</th>
                        <th>Product Name</th>
                        <th>Price</th>
                        <th>Current Stock</th>
                        <th>New Stock</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>

                <tbody id="inventoryTableBody">

                    <tr>
                        <td colspan="7" class="text-center">
                            Loading inventory...
                        </td>
                    </tr>

                </tbody>

            </table>

        </div>

    </div>

</div>

<script>

const csrfToken =
    document.querySelector('meta[name="_csrf"]').content;

const csrfHeader =
    document.querySelector('meta[name="_csrf_header"]').content;

const productApi = "/api/admin/products";
const inventoryApi = "/api/admin/inventory";

let inventoryProducts = [];

// Common API request

async function apiRequest(url, options = {}) {

    const headers = {
        ...(options.headers || {}),
        [csrfHeader]: csrfToken
    };

    const response = await fetch(url, {
        ...options,
        headers,
        credentials: "same-origin"
    });

    const responseText = await response.text();

    let data = responseText;

    try {
        data = responseText ? JSON.parse(responseText) : null;
    } catch (e) {
        // Keep plain-text responses.
    }

    if (!response.ok) {

        const error = new Error(
            typeof data === "string"
                ? data
                : data?.message || "Request failed"
        );

        error.status = response.status;

        throw error;
    }

    return data;
}

// Messages

function showMessage(message, type = "success") {

    const box = document.getElementById("messageBox");

    box.className = "alert alert-" + type;
    box.textContent = message;

    box.classList.remove("d-none");
}

function hideMessage() {

    document.getElementById("messageBox")
        .classList.add("d-none");
}

// Load inventory and products

async function loadInventory() {

    const tbody =
        document.getElementById("inventoryTableBody");

    tbody.innerHTML = `
        <tr>
            <td colspan="7" class="text-center">
                Loading inventory...
            </td>
        </tr>
    `;

    hideMessage();

    try {

        const products = await apiRequest(productApi);

        inventoryProducts = await Promise.all(
            products.map(async product => {

                try {

                    const quantity = await apiRequest(
                        inventoryApi + "/" + product.productId
                    );

                    return {
                        ...product,
                        stock: quantity,
                        inventoryExists: true
                    };

                } catch (error) {

                    console.error(
                        "Inventory fetch failed for product:",
                        product.productId,
                        error
                    );

                    return {
                        ...product,
                        stock: null,
                        inventoryExists: false
                    };
                }
            })
        );

        renderInventory(inventoryProducts);

    } catch (error) {

        console.error("Inventory loading error:", error);

        showMessage(error.message, "danger");

        tbody.innerHTML = `
            <tr>
                <td colspan="7" class="text-center text-danger">
                    Unable to load products.
                </td>
            </tr>
        `;
    }
}

// Render inventory table

function renderInventory(products) {

    const tbody =
        document.getElementById("inventoryTableBody");

    tbody.innerHTML = "";

    if (!products || products.length === 0) {

        tbody.innerHTML = `
            <tr>
                <td colspan="7" class="text-center">
                    No products found.
                </td>
            </tr>
        `;

        return;
    }

    products.forEach(product => {

        const row = document.createElement("tr");

        const stockText = product.inventoryExists
            ? product.stock
            : "Not configured";

        const status = product.inventoryExists
            ? '<span class="badge bg-success">Available</span>'
            : '<span class="badge bg-warning text-dark">Not configured</span>';

        row.innerHTML = `
            <td>\${product.productId}</td>
            <td></td>
            <td>₹\${product.price}</td>
            <td>\${stockText}</td>
            <td>
                <input type="number"
                       class="form-control stock-input"
                       min="0"
                       step="1"
                       value="\${product.inventoryExists ? product.stock : 0}"
                       id="stock-\${product.productId}">
            </td>
            <td>\${status}</td>
            <td>
                <button type="button"
                        class="btn btn-primary btn-sm save-stock-btn">
                    Save Stock
                </button>
            </td>
        `;

        row.children[1].textContent = product.productName;

        row.querySelector(".save-stock-btn")
            .addEventListener("click", () => {
                updateStock(product.productId);
            });

        tbody.appendChild(row);
    });
}

// Search products

function filterProducts() {

    const keyword = document.getElementById("searchInput")
        .value.toLowerCase().trim();

    const filtered = inventoryProducts.filter(product => {

        return String(product.productId).includes(keyword) ||
            product.productName.toLowerCase().includes(keyword);
    });

    renderInventory(filtered);
}

// Update inventory

async function updateStock(productId) {

    const input = document.getElementById("stock-" + productId);

    const quantity = Number(input.value);

    if (!Number.isInteger(quantity) || quantity < 0) {

        showMessage(
            "Please enter a valid non-negative whole number.",
            "danger"
        );

        return;
    }

    const product = inventoryProducts.find(
        p => String(p.productId) === String(productId)
    );

    if (!product) {
        showMessage("Product not found.", "danger");
        return;
    }

    const request = {
        productId: Number(productId),
        availableQuantity: quantity
    };

    try {

        if (product.inventoryExists) {

            await apiRequest(
                inventoryApi + "/" + productId,
                {
                    method: "PUT",
                    headers: {
                        "Content-Type": "application/json"
                    },
                    body: JSON.stringify(request)
                }
            );

        } else {

            await apiRequest(
                inventoryApi,
                {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json"
                    },
                    body: JSON.stringify(request)
                }
            );
        }

        showMessage(
            "Inventory updated successfully for " +
            product.productName + "."
        );

        await loadInventory();

    } catch (error) {

        console.error("Inventory update error:", error);

        showMessage(error.message, "danger");
    }
}

// Initialize

loadInventory();

</script>

</body>
</html>
