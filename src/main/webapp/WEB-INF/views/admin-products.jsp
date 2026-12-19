
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Products - JForce</title>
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
            max-width: 1250px;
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

        .action-btn {
            margin: 2px;
        }

        .form-section {
            display: none;
        }
    </style>
</head>

<body>

<nav class="navbar navbar-dark bg-dark px-4">
    <a class="navbar-brand" href="/admin/dashboard">JForce Admin</a>

    <div>
        <a href="/admin/dashboard" class="btn btn-outline-light btn-sm">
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

<div class="container-fluid main-container">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h2>Product Management</h2>
            <p class="text-muted">Add, update and manage your products.</p>
        </div>

        <button type="button" class="btn btn-primary" onclick="showAddForm()">
            + Add Product
        </button>
    </div>

    <div id="messageBox" class="alert d-none"></div>

    <!-- Add / Edit Form -->

    <div class="page-card mb-4 form-section" id="productFormSection">

        <h4 id="formTitle">Add Product</h4>

        <form id="productForm">

            <input type="hidden" id="productId">

            <div class="row">

                <div class="col-md-6 mb-3">
                    <label class="form-label">Product Name</label>
                    <input type="text" id="productName"
                           class="form-control" required>
                </div>

                <div class="col-md-6 mb-3">
                    <label class="form-label">Price (₹)</label>
                    <input type="number" id="price"
                           class="form-control"
                           min="0.01" step="0.01" required>
                </div>

                <div class="col-md-6 mb-3">
                    <label class="form-label">Category</label>
                    <select id="categoryId" class="form-select" required>
                        <option value="">Select Category</option>
                    </select>
                </div>

                <div class="col-md-6 mb-3">
                    <label class="form-label">Available Quantity</label>
                    <input type="number" id="availableQuantity"
                           class="form-control" min="0" required>
                </div>

                <div class="col-12 mb-3">
                    <label class="form-label">Description</label>
                    <textarea id="description"
                              class="form-control" rows="3"></textarea>
                </div>

            </div>

            <button type="submit" class="btn btn-success" id="saveButton">
                Save Product
            </button>

            <button type="button" class="btn btn-secondary"
                    onclick="hideForm()">
                Cancel
            </button>

        </form>
    </div>

    <!-- Product List -->

    <div class="page-card">

        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4>All Products</h4>

            <button type="button" class="btn btn-outline-primary btn-sm"
                    onclick="loadProducts()">
                Refresh
            </button>
        </div>

        <div class="table-responsive">

            <table class="table table-bordered table-hover align-middle">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Product</th>
                        <th>Category</th>
                        <th>Price</th>
                        <th>Stock</th>
                        <th>Status</th>
                        <th style="min-width: 175px;">Actions</th>
                    </tr>
                </thead>

                <tbody id="productTableBody">
                    <tr>
                        <td colspan="7" class="text-center">
                            Loading products...
                        </td>
                    </tr>
                </tbody>

            </table>

        </div>
    </div>

</div>

<script>

const csrfToken = document.querySelector('meta[name="_csrf"]').content;
const csrfHeader = document.querySelector('meta[name="_csrf_header"]').content;

const productApi = "/api/admin/products";
const categoryApi = "/api/admin/categories";

let products = [];
let categories = [];

// Common API request function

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
        throw new Error(
            typeof data === "string"
                ? data
                : data?.message || "Request failed with status " + response.status
        );
    }

    return data;
}

// Display messages

function showMessage(message, type = "success") {

    const box = document.getElementById("messageBox");

    box.className = "alert alert-" + type;
    box.textContent = message;
    box.classList.remove("d-none");
}

function hideMessage() {
    document.getElementById("messageBox").classList.add("d-none");
}

// Load categories

async function loadCategories() {

    categories = await apiRequest(categoryApi);

    const select = document.getElementById("categoryId");

    select.innerHTML = '<option value="">Select Category</option>';

    categories.forEach(category => {

        if (category.active === true) {

            const option = document.createElement("option");

            option.value = category.categoryId;
            option.textContent = category.categoryName;

            select.appendChild(option);
        }
    });
}

// Load products

async function loadProducts() {

    const tbody = document.getElementById("productTableBody");

    tbody.innerHTML = `
        <tr>
            <td colspan="7" class="text-center">Loading products...</td>
        </tr>
    `;

    try {

        products = await apiRequest(productApi);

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

            const status = product.enabled
                ? '<span class="badge bg-success">Enabled</span>'
                : '<span class="badge bg-secondary">Disabled</span>';

            row.innerHTML = `
                <td>\${product.productId}</td>
                <td></td>
                <td></td>
                <td>₹\${product.price}</td>
                <td>\${product.availableQuantity}</td>
                <td>\${status}</td>
                <td>
                    <button type="button"
                        class="btn btn-warning btn-sm action-btn edit-btn">
                        Edit
                    </button>

                    <button type="button"
                        class="btn btn-sm action-btn toggle-btn
                        \${product.enabled ? 'btn-danger' : 'btn-success'}">
                        \${product.enabled ? 'Disable' : 'Enable'}
                    </button>
                </td>
            `;

            row.children[1].textContent = product.productName;
            row.children[2].textContent = product.categoryName;

            row.querySelector(".edit-btn").addEventListener("click", () => {
                editProduct(product.productId);
            });

            row.querySelector(".toggle-btn").addEventListener("click", () => {
                toggleProduct(product.productId, product.enabled);
            });

            tbody.appendChild(row);
        });

    } catch (error) {

        console.error("Product loading error:", error);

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

// Show Add Product form

function showAddForm() {

    document.getElementById("productForm").reset();

    document.getElementById("productId").value = "";

    document.getElementById("formTitle").textContent = "Add Product";

    document.getElementById("saveButton").textContent = "Save Product";

    document.getElementById("productFormSection").style.display = "block";

    document.getElementById("productFormSection")
        .scrollIntoView({ behavior: "smooth" });

    hideMessage();
}

// Hide form

function hideForm() {
    document.getElementById("productFormSection").style.display = "none";
}

// Edit product

function editProduct(productId) {

    const product = products.find(
        p => String(p.productId) === String(productId)
    );

    if (!product) {
        showMessage("Product not found.", "danger");
        return;
    }

    document.getElementById("productId").value = product.productId;
    document.getElementById("productName").value = product.productName;
    document.getElementById("price").value = product.price;
    document.getElementById("categoryId").value = product.categoryId;
    document.getElementById("availableQuantity").value =
        product.availableQuantity;
    document.getElementById("description").value =
        product.description || "";

    document.getElementById("formTitle").textContent = "Edit Product";
    document.getElementById("saveButton").textContent = "Update Product";

    document.getElementById("productFormSection").style.display = "block";

    document.getElementById("productFormSection")
        .scrollIntoView({ behavior: "smooth" });

    hideMessage();
}

// Save or update product

document.getElementById("productForm")
    .addEventListener("submit", async function(event) {

        event.preventDefault();

        hideMessage();

        const productId = document.getElementById("productId").value;

        const request = {

            productName: document.getElementById("productName").value.trim(),

            description: document.getElementById("description").value.trim(),

            price: Number(document.getElementById("price").value),

            categoryId: Number(document.getElementById("categoryId").value),

            availableQuantity: Number(
                document.getElementById("availableQuantity").value
            )
        };

        const saveButton = document.getElementById("saveButton");

        saveButton.disabled = true;

        try {

            if (productId) {

                await apiRequest(productApi + "/" + productId, {

                    method: "PUT",

                    headers: {
                        "Content-Type": "application/json"
                    },

                    body: JSON.stringify(request)
                });

                showMessage("Product updated successfully.");

            } else {

                await apiRequest(productApi, {

                    method: "POST",

                    headers: {
                        "Content-Type": "application/json"
                    },

                    body: JSON.stringify(request)
                });

                showMessage("Product added successfully.");
            }

            hideForm();

            await loadProducts();

        } catch (error) {

            console.error("Save product error:", error);

            showMessage(error.message, "danger");

        } finally {
            saveButton.disabled = false;
        }
    });

// Enable / Disable product

async function toggleProduct(productId, enabled) {

    const action = enabled ? "disable" : "enable";

    if (!confirm("Are you sure you want to " + action + " this product?")) {
        return;
    }

    try {

        await apiRequest(
            productApi + "/" + productId + "/" + action,
            {
                method: "PUT"
            }
        );

        showMessage("Product " + action + "d successfully.");

        await loadProducts();

    } catch (error) {

        console.error("Toggle product error:", error);

        showMessage(error.message, "danger");
    }
}

// Initialize page

async function initializePage() {

    try {

        await loadCategories();

        await loadProducts();

    } catch (error) {

        console.error("Page initialization error:", error);

        showMessage(error.message, "danger");
    }
}

initializePage();

</script>

</body>
</html>
