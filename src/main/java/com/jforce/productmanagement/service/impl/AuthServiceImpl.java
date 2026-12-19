
package com.jforce.productmanagement.service.impl;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.RegisterRequest;
import com.jforce.productmanagement.dto.response.UserResponse;
import com.jforce.productmanagement.entity.Cart;
import com.jforce.productmanagement.entity.Role;
import com.jforce.productmanagement.entity.User;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.CartRepository;
import com.jforce.productmanagement.repository.RoleRepository;
import com.jforce.productmanagement.repository.UserRepository;
import com.jforce.productmanagement.service.AuthService;

@Service
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final CartRepository cartRepository;
    private final PasswordEncoder passwordEncoder;

    public AuthServiceImpl(UserRepository userRepository,
                           RoleRepository roleRepository,
                           CartRepository cartRepository,
                           PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.cartRepository = cartRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public UserResponse register(RegisterRequest request) {

        if (userRepository.existsByEmail(request.getEmail())) {
            throw new IllegalArgumentException("Email is already registered");
        }

        Role role = roleRepository.findByRoleName("USER")
                .orElseThrow(() ->
                    new ResourceNotFoundException("USER role not found"));

        User user = new User();
        user.setFullName(request.getFullName());
        user.setEmail(request.getEmail());
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        user.setPhone(request.getPhone());
        user.setRole(role);
        user.setEnabled(true);

        User savedUser = userRepository.save(user);

        Cart cart = new Cart();
        cart.setUser(savedUser);
        cartRepository.save(cart);

        UserResponse response = new UserResponse();
        response.setUserId(savedUser.getUserId());
        response.setFullName(savedUser.getFullName());
        response.setEmail(savedUser.getEmail());
        response.setPhone(savedUser.getPhone());
        response.setRoleName(role.getRoleName());
        response.setEnabled(savedUser.getEnabled());

        return response;
    }
}
