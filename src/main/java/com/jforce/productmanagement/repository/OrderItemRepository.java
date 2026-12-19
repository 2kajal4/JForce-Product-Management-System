package com.jforce.productmanagement.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.jforce.productmanagement.entity.OrderItem;

public interface OrderItemRepository
        extends JpaRepository<OrderItem, Long> {

    List<OrderItem> findByOrder_OrderId(Long orderId);

    List<OrderItem> findByProduct_ProductId(Long productId);
}