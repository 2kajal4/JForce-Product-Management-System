 <%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Categories - JForce</title>
    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f5f7fb; }
        .container { margin-top: 35px; }
        .card { border: none; border-radius: 12px; }
    </style>
</head>
<body>

<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="/admin/dashboard">JForce Admin</a>
        <div class="d-flex gap-2">
            <a href="/admin/dashboard" class="btn btn-outline-light btn-sm">Dashboard</a>
            <form action="/logout" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <button type="submit" class="btn btn-danger btn-sm">Logout</button>
            </form>
        </div>
    </div>
</nav>

<div class="container">

    <h2 class="mb-4">Category Management</h2>

    <div id="message"></div>

    <div class="card shadow-sm mb-4">
        <div class="card-body">
            <h5 id="formTitle">Add New Category</h5>

            <form id="categoryForm">
                <input type="hidden" id="categoryId">

                <div class="mb-3">
                    <label class="form-label">Category Name</label>
                    <input type="text" id="categoryName" class="form-control"
                           placeholder="Enter category name" required>
                </div>

                <div class="mb-3">
                    <label class="form-label">Description</label>
                    <textarea id="description" class="form-control"
                              rows="3" placeholder="Enter category description"></textarea>
                </div>

                <button type="submit" class="btn btn-primary" id="saveButton">
                    Add Category
                </button>

                <button type="button" class="btn btn-secondary"
                        id="cancelButton" style="display:none;"
                        onclick="resetForm()">
                    Cancel
                </button>
            </form>
        </div>
    </div>

    <div class="card shadow-sm">
        <div class="card-body">
            <h5 class="mb-3">All Categories</h5>

            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>Category Name</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="categoryTable">
                        <tr>
                            <td colspan="5" class="text-center">Loading categories...</td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

</div>

<script>
const categoryApi = "/api/admin/categories";

const csrfToken = document.querySelector('meta[name="_csrf"]').content;
const csrfHeader = document.querySelector('meta[name="_csrf_header"]').content;

async function apiRequest(url, method = "GET", body = null) {
    const options = {
        method: method,
        headers: {
            [csrfHeader]: csrfToken
        }
    };

    if (body !== null) {
        options.headers["Content-Type"] = "application/json";
        options.body = JSON.stringify(body);
    }

    const response = await fetch(url, options);

    if (!response.ok) {
        const errorText = await response.text();
        throw new Error(errorText || "Request failed");
    }

    if (response.status === 204) return null;

    const contentType = response.headers.get("content-type");
    if (contentType && contentType.includes("application/json")) {
        return response.json();
    }

    return response.text();
}

function showMessage(message, type = "success") {
    document.getElementById("message").innerHTML =
        `<div class="alert alert-${type} alert-dismissible fade show">
            ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>`;
}

async function loadCategories() {
    const table = document.getElementById("categoryTable");

    try {
        const categories = await apiRequest(categoryApi);

        table.innerHTML = "";

        if (!categories || categories.length === 0) {
            table.innerHTML =
                '<tr><td colspan="5" class="text-center">No categories found.</td></tr>';
            return;
        }

        categories.forEach(category => {
            const row = document.createElement("tr");

            const idCell = document.createElement("td");
            idCell.textContent = category.categoryId;

            const nameCell = document.createElement("td");
            nameCell.textContent = category.categoryName;

            const descriptionCell = document.createElement("td");
            descriptionCell.textContent = category.description || "-";

            const statusCell = document.createElement("td");
            const statusBadge = document.createElement("span");
            statusBadge.className = category.active
                ? "badge bg-success"
                : "badge bg-secondary";
            statusBadge.textContent = category.active ? "Active" : "Inactive";
            statusCell.appendChild(statusBadge);

            const actionCell = document.createElement("td");

            const editButton = document.createElement("button");
            editButton.className = "btn btn-warning btn-sm me-2";
            editButton.textContent = "Edit";
            editButton.addEventListener("click", () => editCategory(category));

            const statusButton = document.createElement("button");
            statusButton.className = category.active
                ? "btn btn-danger btn-sm"
                : "btn btn-success btn-sm";
            statusButton.textContent = category.active ? "Deactivate" : "Activate";
            statusButton.addEventListener("click", () =>
                changeCategoryStatus(category.categoryId, category.active)
            );

            actionCell.appendChild(editButton);
            actionCell.appendChild(statusButton);

            row.appendChild(idCell);
            row.appendChild(nameCell);
            row.appendChild(descriptionCell);
            row.appendChild(statusCell);
            row.appendChild(actionCell);

            table.appendChild(row);
        });

    } catch (error) {
        table.innerHTML =
            '<tr><td colspan="5" class="text-center text-danger">Unable to load categories.</td></tr>';
        showMessage(error.message, "danger");
    }
}

document.getElementById("categoryForm").addEventListener("submit", async function(event) {
    event.preventDefault();

    const categoryId = document.getElementById("categoryId").value;

    const request = {
        categoryName: document.getElementById("categoryName").value.trim(),
        description: document.getElementById("description").value.trim()
    };

    if (!request.categoryName) {
        showMessage("Category name is required.", "warning");
        return;
    }

    try {
        if (categoryId) {
            await apiRequest(categoryApi + "/" + categoryId, "PUT", request);
            showMessage("Category updated successfully.");
        } else {
            await apiRequest(categoryApi, "POST", request);
            showMessage("Category created successfully.");
        }

        resetForm();
        loadCategories();

    } catch (error) {
        showMessage(error.message, "danger");
    }
});

function editCategory(category) {
    document.getElementById("categoryId").value = category.categoryId;
    document.getElementById("categoryName").value = category.categoryName;
    document.getElementById("description").value = category.description || "";

    document.getElementById("formTitle").textContent = "Edit Category";
    document.getElementById("saveButton").textContent = "Update Category";
    document.getElementById("cancelButton").style.display = "inline-block";

    window.scrollTo({ top: 0, behavior: "smooth" });
}

async function changeCategoryStatus(categoryId, currentlyActive) {
    const action = currentlyActive ? "deactivate" : "activate";

    try {
        await apiRequest(
            categoryApi + "/" + categoryId + "/" + action,
            "PUT"
        );

        showMessage("Category " + action + "d successfully.");
        loadCategories();

    } catch (error) {
        showMessage(error.message, "danger");
    }
}

function resetForm() {
    document.getElementById("categoryForm").reset();
    document.getElementById("categoryId").value = "";
    document.getElementById("formTitle").textContent = "Add New Category";
    document.getElementById("saveButton").textContent = "Add Category";
    document.getElementById("cancelButton").style.display = "none";
}

loadCategories();
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>