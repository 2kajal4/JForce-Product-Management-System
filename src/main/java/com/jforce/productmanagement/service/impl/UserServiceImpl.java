
package com.jforce.productmanagement.service.impl;

import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.UserRoleUpdateRequest;
import com.jforce.productmanagement.dto.response.UserResponse;
import com.jforce.productmanagement.entity.Role;
import com.jforce.productmanagement.entity.User;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.RoleRepository;
import com.jforce.productmanagement.repository.UserRepository;
import com.jforce.productmanagement.service.UserService;

@Service
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;

    public UserServiceImpl(UserRepository userRepository,
                           RoleRepository roleRepository) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
    }
    @Transactional(readOnly = true)
    @Override
    public UserResponse getUserById(Long userId) {
        return mapToResponse(findUser(userId));
    }
    
    @Transactional(readOnly = true)
    @Override
    public List<UserResponse> getAllUsers() {
        return userRepository.findAll()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional
    public UserResponse updateUserRole(Long userId,
                                       UserRoleUpdateRequest request) {

        User user = findUser(userId);

        Role role = roleRepository.findByRoleName(request.getRoleName())
                .orElseThrow(() ->
                    new ResourceNotFoundException("Role not found"));

        user.setRole(role);

        return mapToResponse(userRepository.save(user));
    }

    @Override
    @Transactional
    public void enableUser(Long userId) {
        User user = findUser(userId);
        user.setEnabled(true);
        userRepository.save(user);
    }

    @Override
    @Transactional
    public void disableUser(Long userId) {
        User user = findUser(userId);
        user.setEnabled(false);
        userRepository.save(user);
    }

    private User findUser(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("User not found"));
    }

    private UserResponse mapToResponse(User user) {
        UserResponse response = new UserResponse();
        response.setUserId(user.getUserId());
        response.setFullName(user.getFullName());
        response.setEmail(user.getEmail());
        response.setPhone(user.getPhone());
        response.setRoleName(user.getRole().getRoleName());
        response.setEnabled(user.getEnabled());
        return response;
    }
}
