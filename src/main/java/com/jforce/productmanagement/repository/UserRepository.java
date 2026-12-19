package com.jforce.productmanagement.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import com.jforce.productmanagement.entity.User;

public interface UserRepository extends JpaRepository<User, Long> {

	@EntityGraph(attributePaths = {"role"})
	Optional<User> findByEmail(String email);

    boolean existsByEmail(String email);

}