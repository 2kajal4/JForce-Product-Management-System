```jsp
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Addresses</title>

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
        <a href="/cart" class="btn btn-outline-light me-2">Cart</a>
        <a href="/dashboard" class="btn btn-outline-light">Dashboard</a>
    </div>
</nav>

<div class="container mt-5">

    <h2 class="mb-4">My Delivery Addresses</h2>

    <div id="message"></div>

    <div class="card shadow-sm mb-5">
        <div class="card-header bg-dark text-white">
            <h5 class="mb-0" id="formTitle">Add New Address</h5>
        </div>

        <div class="card-body">

            <form id="addressForm">

                <div class="mb-3">
                    <label class="form-label">Address Line</label>
                    <input type="text" id="addressLine"
                           class="form-control" required>
                </div>

                <div class="row">

                    <div class="col-md-6 mb-3">
                        <label class="form-label">City</label>
                        <input type="text" id="city"
                               class="form-control" required>
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">State</label>
                        <input type="text" id="state"
                               class="form-control" required>
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Pincode</label>
                        <input type="text" id="pincode"
                               class="form-control" required>
                    </div>

                    <div class="col-md-6 mb-3">
                        <label class="form-label">Country</label>
                        <input type="text" id="country"
                               class="form-control" required>
                    </div>

                </div>

                <div class="form-check mb-3">
                    <input type="checkbox" id="defaultAddress"
                           class="form-check-input">
                    <label class="form-check-label">
                        Set as default address
                    </label>
                </div>

                <button type="submit" class="btn btn-primary"
                        id="submitButton">
                    Save Address
                </button>

                <button type="button" class="btn btn-secondary"
                        id="cancelButton" style="display:none"
                        onclick="resetForm()">
                    Cancel
                </button>

            </form>

        </div>
    </div>

    <h4 class="mb-3">Saved Addresses</h4>

    <div id="addressList" class="row">
        <div class="col-12">Loading addresses...</div>
    </div>

</div>

<script>

const contextPath = '${pageContext.request.contextPath}';

const csrfToken =
    document.querySelector('meta[name="_csrf"]').content;

const csrfHeader =
    document.querySelector('meta[name="_csrf_header"]').content;

let editingAddressId = null;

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

    if (response.status === 204) {
        return null;
    }

    const contentType = response.headers.get("content-type") || "";

    return contentType.includes("application/json")
        ? response.json()
        : response.text();
}

async function loadAddresses() {

    const container = document.getElementById("addressList");

    try {

        const addresses =
            await apiRequest("/api/user/addresses", "GET");

        container.innerHTML = "";

        if (!addresses || addresses.length === 0) {

            const empty = document.createElement("div");
            empty.className = "col-12";
            empty.textContent = "No saved addresses found.";

            container.appendChild(empty);
            return;
        }

        addresses.forEach(address => {

            const column = document.createElement("div");
            column.className = "col-md-6 mb-4";

            const card = document.createElement("div");
            card.className = "card shadow-sm h-100";

            const body = document.createElement("div");
            body.className = "card-body";

            const heading = document.createElement("h5");
            heading.textContent = address.city;

            const line = document.createElement("p");
            line.textContent = address.addressLine;

            const location = document.createElement("p");
            location.textContent =
                address.city + ", " +
                address.state + " - " +
                address.pincode;

            const country = document.createElement("p");
            country.textContent = address.country;

            body.append(heading, line, location, country);

            if (address.defaultAddress) {
                const badge = document.createElement("span");
                badge.className = "badge bg-success mb-3";
                badge.textContent = "Default Address";
                body.appendChild(badge);
            }

            const editButton = document.createElement("button");
            editButton.className = "btn btn-warning btn-sm me-2";
            editButton.textContent = "Edit";
            editButton.onclick = () => editAddress(address);

            const deleteButton = document.createElement("button");
            deleteButton.className = "btn btn-danger btn-sm";
            deleteButton.textContent = "Delete";
            deleteButton.onclick =
                () => deleteAddress(address.addressId);

            body.append(editButton, deleteButton);
            card.appendChild(body);
            column.appendChild(card);
            container.appendChild(column);

        });

    } catch (error) {

        container.textContent = error.message;
    }
}

document.getElementById("addressForm")
    .addEventListener("submit", async function(event) {

        event.preventDefault();

        const addressData = {
            addressLine:
                document.getElementById("addressLine").value.trim(),

            city:
                document.getElementById("city").value.trim(),

            state:
                document.getElementById("state").value.trim(),

            pincode:
                document.getElementById("pincode").value.trim(),

            country:
                document.getElementById("country").value.trim(),

            defaultAddress:
                document.getElementById("defaultAddress").checked
        };

        try {

            if (editingAddressId === null) {

                await apiRequest(
                    "/api/user/addresses",
                    "POST",
                    addressData
                );

                showMessage("Address added successfully.", "success");

            } else {

                await apiRequest(
                    "/api/user/addresses/" + editingAddressId,
                    "PUT",
                    addressData
                );

                showMessage("Address updated successfully.", "success");
            }

            resetForm();
            await loadAddresses();

        } catch (error) {

            showMessage(error.message, "danger");
        }
    });

function editAddress(address) {

    editingAddressId = address.addressId;

    document.getElementById("addressLine").value =
        address.addressLine;

    document.getElementById("city").value =
        address.city;

    document.getElementById("state").value =
        address.state;

    document.getElementById("pincode").value =
        address.pincode;

    document.getElementById("country").value =
        address.country;

    document.getElementById("defaultAddress").checked =
        address.defaultAddress === true;

    document.getElementById("formTitle").textContent =
        "Update Address";

    document.getElementById("submitButton").textContent =
        "Update Address";

    document.getElementById("cancelButton").style.display =
        "inline-block";

    window.scrollTo({ top: 0, behavior: "smooth" });
}

async function deleteAddress(addressId) {

    if (!confirm("Are you sure you want to delete this address?")) {
        return;
    }

    try {

        await apiRequest(
            "/api/user/addresses/" + addressId,
            "DELETE"
        );

        showMessage("Address deleted successfully.", "success");

        await loadAddresses();

    } catch (error) {

        showMessage(error.message, "danger");
    }
}

function resetForm() {

    document.getElementById("addressForm").reset();

    editingAddressId = null;

    document.getElementById("formTitle").textContent =
        "Add New Address";

    document.getElementById("submitButton").textContent =
        "Save Address";

    document.getElementById("cancelButton").style.display =
        "none";
}

loadAddresses();

</script>

</body>
</html>
```