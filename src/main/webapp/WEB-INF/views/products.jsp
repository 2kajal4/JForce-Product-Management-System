
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Browse Products | Product Management System</title>

    <meta name="_csrf" content="${_csrf.token}">
    <meta name="_csrf_header" content="${_csrf.headerName}">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body class="bg-light">

    <!-- NAVBAR -->
    <nav class="navbar navbar-dark bg-dark">
        <div class="container">

            <a class="navbar-brand fw-bold"
               href="${pageContext.request.contextPath}/dashboard">
                Product Management System
            </a>

            <div class="d-flex gap-2">

                <a href="${pageContext.request.contextPath}/cart"
                   class="btn btn-outline-light btn-sm">
                    Shopping Cart
                </a>

                <a href="${pageContext.request.contextPath}/dashboard"
                   class="btn btn-outline-light btn-sm">
                    Dashboard
                </a>

            </div>
        </div>
    </nav>


    <!-- MAIN CONTENT -->
    <div class="container mt-5">

        <div class="mb-4">
            <h2>Browse Products</h2>

            <p class="text-muted">
                Explore our available products.
            </p>
        </div>


        <!-- MESSAGE -->
        <div id="messageBox" class="alert d-none"></div>


        <!-- PRODUCT LIST -->
        <div class="row g-4">

            <c:forEach var="product" items="${products}">

                <div class="col-md-4">

                    <div class="card shadow-sm h-100">

                        <div class="card-body">

                            <h5 class="card-title">
                                <c:out value="${product.productName}"/>
                            </h5>

                            <p class="text-muted">
                                <c:out value="${product.description}"/>
                            </p>

                            <hr>

                            <p>
                                <strong>Price:</strong>
                                ₹<c:out value="${product.price}"/>
                            </p>

                            <p>
                                <strong>Category:</strong>
                                <c:out value="${product.categoryName}"/>
                            </p>

                            <p>
                                <strong>Available Stock:</strong>

                                <span id="stock-${product.productId}">
                                    <c:out value="${product.availableQuantity}"/>
                                </span>
                            </p>

                            <div class="mb-3">

                                <label class="form-label">
                                    Quantity
                                </label>

                                <input type="number"
                                       class="form-control"
                                       id="quantity-${product.productId}"
                                       value="1"
                                       min="1"
                                       max="${product.availableQuantity}"
                                       ${product.availableQuantity <= 0 ? 'disabled' : ''}>

                            </div>

                            <button type="button"
                                    class="btn btn-primary w-100"
                                    onclick="addToCart(${product.productId})"
                                    ${product.availableQuantity <= 0 ? 'disabled' : ''}>

                                ${product.availableQuantity <= 0 ? 'Out of Stock' : 'Add to Cart'}

                            </button>

                        </div>

                    </div>

                </div>

            </c:forEach>


            <c:if test="${empty products}">

                <div class="col-12">

                    <div class="alert alert-info">
                        No products are currently available.
                    </div>

                </div>

            </c:if>

        </div>

    </div>


    <!-- JAVASCRIPT -->
    <script>

        const contextPath = '${pageContext.request.contextPath}';

        const csrfToken = document.querySelector(
            'meta[name="_csrf"]').content;

        const csrfHeader = document.querySelector(
            'meta[name="_csrf_header"]').content;


        function showMessage(message, type) {

            const messageBox = document.getElementById("messageBox");

            messageBox.className = "alert alert-" + type;
            messageBox.textContent = message;

            messageBox.classList.remove("d-none");
        }


        async function addToCart(productId) {

            const quantityInput = document.getElementById(
                "quantity-" + productId);

            const quantity = Number(quantityInput.value);

            const stock = Number(
                document.getElementById("stock-" + productId).textContent
            );

            if (!Number.isInteger(quantity) || quantity <= 0) {
                showMessage("Please enter a valid quantity.", "warning");
                return;
            }

            if (quantity > stock) {
                showMessage("Requested quantity exceeds available stock.", "warning");
                return;
            }

            try {

                const response = await fetch(
                    contextPath + "/api/user/cart/items",
                    {
                        method: "POST",

                        headers: {
                            "Content-Type": "application/json",
                            [csrfHeader]: csrfToken
                        },

                        body: JSON.stringify({
                            productId: productId,
                            quantity: quantity
                        })
                    }
                );

                const result = await response.json();

                if (!response.ok) {
                    throw new Error(
                        result.message || "Unable to add product to cart."
                    );
                }

                showMessage(
                    "Product added to cart successfully!",
                    "success"
                );

                quantityInput.value = 1;

            } catch (error) {

                showMessage(error.message, "danger");

            }
        }

    </script>

</body>
</html>
