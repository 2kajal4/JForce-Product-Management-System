
package com.jforce.productmanagement.controller;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.UserRoleUpdateRequest;
import com.jforce.productmanagement.dto.response.UserResponse;
import com.jforce.productmanagement.service.UserService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/super-admin/users")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping
    public ResponseEntity<List<UserResponse>> getAllUsers() {
        return ResponseEntity.ok(userService.getAllUsers());
    }

    @GetMapping("/{userId}")
    public ResponseEntity<UserResponse> getUserById(
            @PathVariable Long userId) {

        return ResponseEntity.ok(userService.getUserById(userId));
    }

    @PutMapping("/{userId}/role")
    public ResponseEntity<UserResponse> updateUserRole(
            @PathVariable Long userId,
            @Valid @RequestBody UserRoleUpdateRequest request) {

        return ResponseEntity.ok(
                userService.updateUserRole(userId, request));
    }

    @PutMapping("/{userId}/enable")
    public ResponseEntity<String> enableUser(
            @PathVariable Long userId) {

        userService.enableUser(userId);

        return ResponseEntity.ok("User enabled successfully");
    }

    @PutMapping("/{userId}/disable")
    public ResponseEntity<String> disableUser(
            @PathVariable Long userId) {

        userService.disableUser(userId);

        return ResponseEntity.ok("User disabled successfully");
    }
}
