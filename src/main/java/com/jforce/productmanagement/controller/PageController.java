
package com.jforce.productmanagement.controller;

import com.jforce.productmanagement.security.CustomUserDetails;
import com.jforce.productmanagement.service.ProductService;

import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PageController {

    private final ProductService productService;

    public PageController(ProductService productService) {
        this.productService = productService;
    }

    @GetMapping("/login")
    public String loginPage() {
        return "login";
    }

    @GetMapping("/register")
    public String registerPage() {
        return "register";
    }

    @GetMapping("/dashboard")
    public String dashboardPage(
            @AuthenticationPrincipal CustomUserDetails user,
            Model model) {

        model.addAttribute("fullName", user.getFullName());
        model.addAttribute("email", user.getUsername());
        model.addAttribute("role", user.getRoleName());

        return "dashboard";
    }

    @GetMapping("/products")
    public String productsPage(Model model) {

        model.addAttribute("products",
                productService.getAllProducts());

        return "products";
    }

    @GetMapping("/error-page")
    public String errorPage() {
        return "error";
    }
    @GetMapping("/cart")
    public String cartPage() {
        return "cart";
    }
    
    @GetMapping("/addresses")
    public String addressesPage() {
        return "addresses";
    }
    
    @GetMapping("/checkout")
    public String checkoutPage() {
        return "checkout";
    }
    @GetMapping("/orders")
    public String ordersPage() {
        return "orders";
    }
    
    @GetMapping("/admin/dashboard")
    public String adminDashboard(
            @AuthenticationPrincipal CustomUserDetails user,
            Model model) {

        model.addAttribute("fullName", user.getFullName());
        model.addAttribute("email", user.getUsername());
        model.addAttribute("role", user.getRoleName());

        return "admin-dashboard";
    }

    @GetMapping("/admin/products")
    public String adminProducts(Model model) {
        model.addAttribute("products", productService.getAllProducts());
        return "admin-products";
    }
    
    @GetMapping("/admin/inventory")
    public String adminInventory() {
        return "admin-inventory";
    }
    
    @GetMapping("/admin/categories")
    public String adminCategories() {
        return "admin-categories";
    }
    
    @GetMapping("/super-admin/dashboard")
    public String superAdminDashboard(
            @AuthenticationPrincipal CustomUserDetails user,
            Model model) {

        model.addAttribute("fullName", user.getFullName());
        model.addAttribute("email", user.getUsername());
        model.addAttribute("role", user.getRoleName());

        return "super-admin-dashboard";
    }
    
    @GetMapping("/super-admin/users")
    public String superAdminUsers() {
        return "super-admin-users";
    }
    
    @GetMapping("/super-admin/orders")
    public String superAdminOrders() {
        return "super-admin-orders";
    }
   
}
