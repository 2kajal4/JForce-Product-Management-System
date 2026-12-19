 <%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Users - JForce</title>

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

    <h2 class="mb-4">User Management</h2>

    <div id="message"></div>

    <div class="card shadow-sm">
        <div class="card-body">

            <h5 class="mb-3">All Registered Users</h5>

            <div class="table-responsive">
                <table class="table table-bordered table-hover align-middle">

                    <thead class="table-dark">
                        <tr>
                            <th>User ID</th>
                            <th>Full Name</th>
                            <th>Email</th>
                            <th>Current Role</th>
                            <th>Account Status</th>
                            <th>Change Role</th>
                            <th>Actions</th>
                        </tr>
                    </thead>

                    <tbody id="userTable">
                        <tr>
                            <td colspan="7" class="text-center">
                                Loading users...
                            </td>
                        </tr>
                    </tbody>

                </table>
            </div>

        </div>
    </div>

</div>

<script>

const userApi = "/api/super-admin/users";

const csrfToken =
    document.querySelector('meta[name="_csrf"]').content;

const csrfHeader =
    document.querySelector('meta[name="_csrf_header"]').content;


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

    const messageBox = document.getElementById("message");

    messageBox.innerHTML = "";

    const alert = document.createElement("div");
    alert.className = "alert alert-" + type;
    alert.textContent = message;

    messageBox.appendChild(alert);
}


async function loadUsers() {

    const table = document.getElementById("userTable");

    try {

        const users = await apiRequest(userApi);

        table.innerHTML = "";

        if (!users || users.length === 0) {

            table.innerHTML =
                '<tr><td colspan="7" class="text-center">No users found.</td></tr>';

            return;
        }

        users.forEach(user => {

            const row = document.createElement("tr");

            const idCell = document.createElement("td");
            idCell.textContent = user.userId;

            const nameCell = document.createElement("td");
            nameCell.textContent = user.fullName;

            const emailCell = document.createElement("td");
            emailCell.textContent = user.email;

            const roleCell = document.createElement("td");
            roleCell.textContent = user.roleName;

            const statusCell = document.createElement("td");

            const statusBadge = document.createElement("span");

            statusBadge.className = user.enabled
                ? "badge bg-success"
                : "badge bg-secondary";

            statusBadge.textContent = user.enabled
                ? "Enabled"
                : "Disabled";

            statusCell.appendChild(statusBadge);

            const roleActionCell = document.createElement("td");

            const roleSelect = document.createElement("select");
            roleSelect.className = "form-select form-select-sm";

            ["USER", "ADMIN", "SUPER_ADMIN"].forEach(role => {

                const option = document.createElement("option");

                option.value = role;
                option.textContent = role;

                if (role === user.roleName) {
                    option.selected = true;
                }

                roleSelect.appendChild(option);

            });

            const updateRoleButton = document.createElement("button");

            updateRoleButton.className = "btn btn-primary btn-sm mt-2";
            updateRoleButton.textContent = "Update Role";

            updateRoleButton.addEventListener("click", () => {

                updateUserRole(user.userId, roleSelect.value);

            });

            roleActionCell.appendChild(roleSelect);
            roleActionCell.appendChild(updateRoleButton);

            const actionCell = document.createElement("td");

            const statusButton = document.createElement("button");

            statusButton.className = user.enabled
                ? "btn btn-danger btn-sm"
                : "btn btn-success btn-sm";

            statusButton.textContent = user.enabled
                ? "Disable"
                : "Enable";

            statusButton.addEventListener("click", () => {

                changeUserStatus(user.userId, user.enabled);

            });

            actionCell.appendChild(statusButton);

            row.appendChild(idCell);
            row.appendChild(nameCell);
            row.appendChild(emailCell);
            row.appendChild(roleCell);
            row.appendChild(statusCell);
            row.appendChild(roleActionCell);
            row.appendChild(actionCell);

            table.appendChild(row);

        });

    } catch (error) {

        table.innerHTML =
            '<tr><td colspan="7" class="text-center text-danger">Unable to load users.</td></tr>';

        showMessage(error.message, "danger");

    }

}


async function updateUserRole(userId, roleName) {

    if (!confirm("Are you sure you want to change this user's role?")) {
        return;
    }

    try {

        await apiRequest(
            userApi + "/" + userId + "/role",
            "PUT",
            { roleName: roleName }
        );

        showMessage("User role updated successfully.");

        loadUsers();

    } catch (error) {

        showMessage(error.message, "danger");

    }

}


async function changeUserStatus(userId, currentlyEnabled) {

    const action = currentlyEnabled ? "disable" : "enable";

    if (!confirm("Are you sure you want to " + action + " this account?")) {
        return;
    }

    try {

        await apiRequest(
            userApi + "/" + userId + "/" + action,
            "PUT"
        );

        showMessage("User account " + action + "d successfully.");

        loadUsers();

    } catch (error) {

        showMessage(error.message, "danger");

    }

}


loadUsers();

</script>

</body>
</html>