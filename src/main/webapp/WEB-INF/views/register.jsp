
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Register | Product Management System</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body class="auth-page">

<div class="container">
    <div class="row justify-content-center align-items-center min-vh-100">

        <div class="col-md-6 col-lg-5">

            <div class="card shadow auth-card">

                <div class="card-body p-4">

                    <h2 class="text-center mb-2">Create Account</h2>

                    <p class="text-center text-muted mb-4">
                        Register to get started
                    </p>

                    <c:if test="${not empty errorMessage}">
                        <div class="alert alert-danger">
                            ${errorMessage}
                        </div>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/register"
                          method="post"
                          onsubmit="return validatePasswords()">

                        <input type="hidden"
                               name="${_csrf.parameterName}"
                               value="${_csrf.token}">

                        <div class="mb-3">
                            <label class="form-label">Full Name</label>

                            <input type="text"
                                   name="fullName"
                                   class="form-control"
                                   placeholder="Enter your full name"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Email Address</label>

                            <input type="email"
                                   name="email"
                                   class="form-control"
                                   placeholder="Enter your email"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Phone Number</label>

                            <input type="tel"
                                   name="phone"
                                   class="form-control"
                                   placeholder="Enter your phone number"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Password</label>

                            <input type="password"
                                   id="password"
                                   name="password"
                                   class="form-control"
                                   placeholder="Create a password"
                                   minlength="8"
                                   required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Confirm Password</label>

							<input type="password"
							       id="confirmPassword"
							       name="confirmPassword"
							       class="form-control"
							       placeholder="Confirm your password"
							       minlength="8"
							       required>
                        </div>

                        <button type="submit"
                                class="btn btn-primary w-100 mt-2">
                            Register
                        </button>

                    </form>

                    <div class="text-center mt-4">

                        <span>Already have an account?</span>

                        <a href="${pageContext.request.contextPath}/login">
                            Login
                        </a>

                    </div>

                </div>
            </div>

            <p class="text-center text-muted mt-3">
                Product Management System
            </p>

        </div>
    </div>
</div>

<script>
    function validatePasswords() {

        const password = document.getElementById("password").value;
        const confirmPassword =
            document.getElementById("confirmPassword").value;

        if (password !== confirmPassword) {
            alert("Passwords do not match!");
            return false;
        }

        return true;
    }
</script>

</body>
</html>
