package com.jforce.productmanagement.service;

import com.jforce.productmanagement.dto.request.RegisterRequest;
import com.jforce.productmanagement.dto.response.UserResponse;

public interface AuthService {

    UserResponse register(RegisterRequest request);
}