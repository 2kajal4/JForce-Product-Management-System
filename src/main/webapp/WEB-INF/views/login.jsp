
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Login | Product Management System</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>

<body class="auth-page">

    <div class="container">
        <div class="row justify-content-center align-items-center min-vh-100">

            <div class="col-md-5 col-lg-4">

                <div class="card shadow auth-card">

                    <div class="card-body p-4">

                        <h2 class="text-center mb-2">
                            Welcome Back
                        </h2>

                        <p class="text-center text-muted mb-4">
                            Login to your account
                        </p>

                        <c:if test="${param.error != null}">
                            <div class="alert alert-danger">
                                Invalid email or password.
                            </div>
                        </c:if>

                        <c:if test="${param.logout != null}">
                            <div class="alert alert-success">
                                You have been logged out successfully.
                            </div>
                        </c:if>
						<c:if test="${param.registered != null}">
						    <div class="alert alert-success">
						        Registration successful! Please login.
						    </div>
						</c:if>

                        <form action="${pageContext.request.contextPath}/login"
                              method="post">

                            <input type="hidden"
                                   name="${_csrf.parameterName}"
                                   value="${_csrf.token}">

                            <div class="mb-3">
                                <label class="form-label">Email Address</label>

                                <input type="email"
                                       name="email"
                                       class="form-control"
                                       placeholder="Enter your email"
                                       required>
                            </div>

                            <div class="mb-3">
                                <label class="form-label">Password</label>

                                <input type="password"
                                       name="password"
                                       class="form-control"
                                       placeholder="Enter your password"
                                       required>
                            </div>

                            <button type="submit"
                                    class="btn btn-primary w-100 mt-2">
                                Login
                            </button>

                        </form>

                        <div class="text-center mt-4">
                            <span>Don't have an account?</span>
                            <a href="${pageContext.request.contextPath}/register">
                                Register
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

</body>
</html>
