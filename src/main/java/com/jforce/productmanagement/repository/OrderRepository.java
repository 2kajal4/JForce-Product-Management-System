package com.jforce.productmanagement.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.jforce.productmanagement.entity.Order;
import com.jforce.productmanagement.enums.OrderStatus;

public interface OrderRepository
        extends JpaRepository<Order, Long> {

    List<Order> findByUser_UserId(Long userId);

    List<Order> findByOrderStatus(OrderStatus orderStatus);

    List<Order> findAllByOrderByOrderDateDesc();

    List<Order> findByUser_UserIdOrderByOrderDateDesc(
            Long userId);
    
    Optional<Order> findByOrderIdAndUser_UserId(
            Long orderId, Long userId);
}