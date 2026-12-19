package com.jforce.productmanagement.service;

import java.util.List;

import com.jforce.productmanagement.dto.request.UserRoleUpdateRequest;
import com.jforce.productmanagement.dto.response.UserResponse;

public interface UserService {

    UserResponse getUserById(Long userId);

    List<UserResponse> getAllUsers();

    UserResponse updateUserRole(Long userId, UserRoleUpdateRequest request);

    void enableUser(Long userId);

    void disableUser(Long userId);
}