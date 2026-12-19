# JForce – Product Management & Order Processing System

A role-based Product Management and Order Processing web application developed using Spring Boot, Spring MVC, Spring Data JPA, Hibernate, MySQL and JSP.

## Project Overview

JForce is a web-based application that allows customers to browse products, manage shopping carts, save delivery addresses and place orders. It also provides administrative functionality for managing products, inventory, categories and users.

The application follows a layered architecture with separate controllers, services, repositories, entities and DTOs.

## Technology Stack

- **Backend:** Java 17, Spring Boot
- **Web:** Spring MVC, JSP, HTML, CSS, JavaScript, Bootstrap
- **Database:** MySQL
- **ORM:** Spring Data JPA, Hibernate
- **Security:** Spring Security, BCrypt Password Encoding
- **Build Tool:** Maven
- **Testing:** Postman
- **Version Control:** Git and GitHub

## User Roles and Features

### 1. USER
- Register and log in.
- Browse available products.
- Search products and filter by category.
- Add, update and remove cart items.
- Manage delivery addresses.
- Place orders through checkout.
- View order history and order details.

### 2. ADMIN
- Add and update products.
- Manage product prices.
- Update inventory quantities.
- Enable and disable products.
- Create and manage product categories.

### 3. SUPER ADMIN
- Access administrative functionality.
- View and manage registered users.
- Update user roles.
- Enable and disable user accounts.
- Manage categories, products and inventory.
- View all customer orders.

## Key Backend Features

- Layered application architecture.
- RESTful API endpoints.
- DTO-based request and response handling.
- Input validation using Jakarta Bean Validation.
- Centralized exception handling.
- Role-based authorization using Spring Security.
- Password encryption using BCrypt.
- Transaction management during checkout.
- Inventory validation before order placement.
- Inventory reduction only after successful checkout.
- Pessimistic locking for inventory updates during checkout.

## Database

MySQL database name:

`product_management_db`

Main database tables:

- users
- roles
- products
- categories
- inventory
- cart
- cart_items
- addresses
- orders
- order_items

## Project Setup

### Prerequisites

- Java 17 or later
- MySQL Server
- Maven
- Spring Tool Suite (STS) or another Java IDE

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/JForce-Product-Management-System.git
```

### 2. Create the Database

```sql
CREATE DATABASE product_management_db;
```

### 3. Configure Database Connection

Configure your MySQL connection in `application.properties`.

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/product_management_db
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.format_sql=true
```

Set the `DB_USERNAME` and `DB_PASSWORD` environment variables before starting the application.

Create the required tables and initial role records before running the application.

### 4. Build the Project

```bash
mvn clean install
```

### 5. Run the Application

Run the main Spring Boot application class from STS, or execute:

```bash
mvn spring-boot:run
```

### 6. Open the Application

```text
http://localhost:8080
```

## REST API Overview

| Module | Base Endpoint | Operations |
|---|---|---|
| Authentication | `/api/auth` | Registration |
| Users | `/api/super-admin/users` | User and role management |
| Products | `/api/user/products` | Browse and search products |
| Admin Products | `/api/admin/products` | Product management |
| Categories | `/api/admin/categories` | Category management |
| Inventory | `/api/admin/inventory` | Inventory management |
| Cart | `/api/user/cart` | Cart operations |
| Addresses | `/api/user/addresses` | Address management |
| Orders | `/api/user/orders` | Checkout and order history |
| All Orders | `/api/super-admin/orders` | View all orders |

## Security

- Session-based authentication.
- Role-based access control.
- BCrypt password hashing.
- CSRF protection.
- Restricted administrative endpoints.

## Author

Developed as a Java Full Stack Development project.

**Project:** JForce – Product Management & Order Processing System
