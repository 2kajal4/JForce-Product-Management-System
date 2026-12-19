
package com.jforce.productmanagement.controller;

import com.jforce.productmanagement.dto.request.RegisterRequest;
import com.jforce.productmanagement.service.AuthService;

import jakarta.validation.Valid;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class RegistrationController {

    private final AuthService authService;

    public RegistrationController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public String register(
            @Valid @ModelAttribute RegisterRequest request,
            BindingResult result,
            @RequestParam("confirmPassword") String confirmPassword,
            Model model) {

        if (result.hasErrors()) {
            model.addAttribute("errorMessage",
                    "Please enter valid registration details.");
            return "register";
        }

        if (!request.getPassword().equals(confirmPassword)) {
            model.addAttribute("errorMessage",
                    "Passwords do not match.");
            return "register";
        }

        try {
            authService.register(request);

            return "redirect:/login?registered=true";

        } catch (IllegalArgumentException ex) {

            model.addAttribute("errorMessage", ex.getMessage());

            return "register";
        }
    }
}
