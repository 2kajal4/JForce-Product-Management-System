
package com.jforce.productmanagement.service.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.CheckoutRequest;
import com.jforce.productmanagement.dto.response.AddressResponse;
import com.jforce.productmanagement.dto.response.OrderItemResponse;
import com.jforce.productmanagement.dto.response.OrderResponse;

import com.jforce.productmanagement.entity.Address;
import com.jforce.productmanagement.entity.Cart;
import com.jforce.productmanagement.entity.CartItem;
import com.jforce.productmanagement.entity.Inventory;
import com.jforce.productmanagement.entity.Order;
import com.jforce.productmanagement.entity.OrderItem;
import com.jforce.productmanagement.entity.User;

import com.jforce.productmanagement.enums.OrderStatus;

import com.jforce.productmanagement.exception.ResourceNotFoundException;

import com.jforce.productmanagement.repository.AddressRepository;
import com.jforce.productmanagement.repository.CartItemRepository;
import com.jforce.productmanagement.repository.CartRepository;
import com.jforce.productmanagement.repository.InventoryRepository;
import com.jforce.productmanagement.repository.OrderRepository;
import com.jforce.productmanagement.repository.UserRepository;

import com.jforce.productmanagement.service.OrderService;

@Service
public class OrderServiceImpl implements OrderService {

    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final InventoryRepository inventoryRepository;

    public OrderServiceImpl(
            OrderRepository orderRepository,
            UserRepository userRepository,
            AddressRepository addressRepository,
            CartRepository cartRepository,
            CartItemRepository cartItemRepository,
            InventoryRepository inventoryRepository) {

        this.orderRepository = orderRepository;
        this.userRepository = userRepository;
        this.addressRepository = addressRepository;
        this.cartRepository = cartRepository;
        this.cartItemRepository = cartItemRepository;
        this.inventoryRepository = inventoryRepository;
    }

    // CHECKOUT AND PLACE ORDER
    @Override
    @Transactional
    public OrderResponse checkout(Long userId, CheckoutRequest request) {

        // Step 1: Find user.
        User user = userRepository.findById(userId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("User not found"));

        // Step 2: Verify that the address belongs to this user.
        Address address = addressRepository
                .findByAddressIdAndUser_UserId(
                        request.getAddressId(), userId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Address not found"));

        // Step 3: Find user's cart.
        Cart cart = cartRepository.findByUser_UserId(userId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Cart not found"));

        // Step 4: Get cart items.
        List<CartItem> cartItems = new ArrayList<>(
                cartItemRepository.findByCart_CartId(cart.getCartId()));

        if (cartItems.isEmpty()) {
            throw new IllegalArgumentException("Cart is empty");
        }

        /*
         * Step 5: Sort cart items by product ID.
         * This ensures inventory rows are locked in a consistent order,
         * reducing the possibility of deadlocks.
         */
        cartItems.sort((first, second) ->
                Long.compare(
                        first.getProduct().getProductId(),
                        second.getProduct().getProductId()));

        /*
         * Step 6: Validate products and lock inventory rows.
         * PESSIMISTIC_WRITE prevents concurrent checkouts from
         * purchasing the same available stock.
         */
        List<Inventory> inventories = new ArrayList<>();

        for (CartItem cartItem : cartItems) {

            if (!Boolean.TRUE.equals(
                    cartItem.getProduct().getEnabled())) {

                throw new IllegalArgumentException(
                        "Product is disabled: "
                        + cartItem.getProduct().getProductName());
            }

            Inventory inventory = inventoryRepository
                    .findByProductIdWithLock(
                            cartItem.getProduct().getProductId())
                    .orElseThrow(() ->
                            new ResourceNotFoundException(
                                    "Inventory not found for product: "
                                    + cartItem.getProduct().getProductName()));

            if (inventory.getAvailableQuantity()
                    < cartItem.getQuantity()) {

                throw new IllegalArgumentException(
                        "Insufficient inventory for product: "
                        + cartItem.getProduct().getProductName());
            }

            inventories.add(inventory);
        }

        // Step 7: Calculate total order amount.
        BigDecimal totalAmount = BigDecimal.ZERO;

        for (CartItem cartItem : cartItems) {

            BigDecimal subtotal = cartItem.getProduct().getPrice()
                    .multiply(BigDecimal.valueOf(
                            cartItem.getQuantity()));

            totalAmount = totalAmount.add(subtotal);
        }

        // Step 8: Create order.
        Order order = new Order();

        order.setUser(user);
        order.setAddress(address);
        order.setTotalAmount(totalAmount);
        order.setOrderStatus(OrderStatus.PLACED);

        List<OrderItem> orderItems = new ArrayList<>();

        for (CartItem cartItem : cartItems) {

            OrderItem orderItem = new OrderItem();

            orderItem.setOrder(order);
            orderItem.setProduct(cartItem.getProduct());

            // Save product name as a snapshot.
            orderItem.setProductName(
                    cartItem.getProduct().getProductName());

            orderItem.setQuantity(cartItem.getQuantity());

            orderItem.setUnitPrice(
                    cartItem.getProduct().getPrice());

            BigDecimal subtotal = cartItem.getProduct().getPrice()
                    .multiply(BigDecimal.valueOf(
                            cartItem.getQuantity()));

            orderItem.setSubtotal(subtotal);

            orderItems.add(orderItem);
        }

        order.setOrderItems(orderItems);

        // Step 9: Reduce inventory after all items are validated.
        for (int i = 0; i < cartItems.size(); i++) {

            Inventory inventory = inventories.get(i);

            inventory.setAvailableQuantity(
                    inventory.getAvailableQuantity()
                    - cartItems.get(i).getQuantity());

            inventoryRepository.save(inventory);
        }

        // Step 10: Save order.
        Order savedOrder = orderRepository.save(order);

        // Step 11: Clear cart after successful order creation.
        cartItemRepository.deleteByCart_CartId(cart.getCartId());

        // Step 12: Return order response.
        return mapToResponse(savedOrder);
    }

    // GET A PARTICULAR ORDER BELONGING TO THE USER
    @Override
    @Transactional(readOnly = true)
    public OrderResponse getOrderById(Long userId, Long orderId) {

        Order order = orderRepository
                .findByOrderIdAndUser_UserId(orderId, userId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Order not found"));

        return mapToResponse(order);
    }

    // GET ALL ORDERS OF A PARTICULAR USER
    @Override
    @Transactional(readOnly = true)
    public List<OrderResponse> getUserOrders(Long userId) {

        return orderRepository
                .findByUser_UserIdOrderByOrderDateDesc(userId)
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    // GET ALL ORDERS (SUPER ADMIN)
    @Override
    @Transactional(readOnly = true)
    public List<OrderResponse> getAllOrders() {

        return orderRepository
                .findAllByOrderByOrderDateDesc()
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    // CONVERT ORDER ENTITY INTO ORDER RESPONSE DTO
    private OrderResponse mapToResponse(Order order) {

        OrderResponse response = new OrderResponse();

        response.setOrderId(order.getOrderId());
        response.setTotalAmount(order.getTotalAmount());
        response.setOrderStatus(order.getOrderStatus().name());
        response.setOrderDate(order.getOrderDate());

        // Map order items.
        List<OrderItemResponse> items = new ArrayList<>();

        for (OrderItem orderItem : order.getOrderItems()) {

            OrderItemResponse itemResponse = new OrderItemResponse();

            itemResponse.setOrderItemId(
                    orderItem.getOrderItemId());

            itemResponse.setProductId(
                    orderItem.getProduct().getProductId());

            itemResponse.setProductName(
                    orderItem.getProductName());

            itemResponse.setQuantity(
                    orderItem.getQuantity());

            itemResponse.setUnitPrice(
                    orderItem.getUnitPrice());

            itemResponse.setSubtotal(
                    orderItem.getSubtotal());

            items.add(itemResponse);
        }

        response.setItems(items);

        // Map delivery address.
        Address address = order.getAddress();

        AddressResponse addressResponse = new AddressResponse();

        addressResponse.setAddressId(address.getAddressId());
        addressResponse.setAddressLine(address.getAddressLine());
        addressResponse.setCity(address.getCity());
        addressResponse.setState(address.getState());
        addressResponse.setPincode(address.getPincode());
        addressResponse.setCountry(address.getCountry());
        addressResponse.setDefaultAddress(
                address.getDefaultAddress());

        response.setDeliveryAddress(addressResponse);

        return response;
    }
}
