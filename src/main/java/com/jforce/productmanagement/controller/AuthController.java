
package com.jforce.productmanagement.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.RegisterRequest;
import com.jforce.productmanagement.dto.response.ApiResponse;
import com.jforce.productmanagement.dto.response.UserResponse;
import com.jforce.productmanagement.service.AuthService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/auth")
@Validated
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    // USER REGISTRATION
    @PostMapping("/register")
    public ResponseEntity<ApiResponse<UserResponse>> register(
            @Valid @RequestBody RegisterRequest request) {

        UserResponse user = authService.register(request);

        ApiResponse<UserResponse> response = new ApiResponse<>();

        response.setMessage("User registered successfully");
        response.setData(user);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(response);
    }
}
