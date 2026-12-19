
package com.jforce.productmanagement.service.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.CartItemRequest;
import com.jforce.productmanagement.dto.response.CartItemResponse;
import com.jforce.productmanagement.dto.response.CartResponse;
import com.jforce.productmanagement.entity.Cart;
import com.jforce.productmanagement.entity.CartItem;
import com.jforce.productmanagement.entity.Product;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.CartItemRepository;
import com.jforce.productmanagement.repository.CartRepository;
import com.jforce.productmanagement.repository.ProductRepository;
import com.jforce.productmanagement.repository.UserRepository;
import com.jforce.productmanagement.service.CartService;

@Service
public class CartServiceImpl implements CartService {

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public CartServiceImpl(CartRepository cartRepository,
                           CartItemRepository cartItemRepository,
                           ProductRepository productRepository,
                           UserRepository userRepository) {
        this.cartRepository = cartRepository;
        this.cartItemRepository = cartItemRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
    }

    @Override
    @Transactional(readOnly = true)
    public CartResponse getCart(Long userId) {
        return mapToResponse(findCart(userId));
    }

    @Override
    @Transactional
    public CartResponse addItem(Long userId, CartItemRequest request) {

        if (request.getQuantity() == null || request.getQuantity() <= 0) {
            throw new IllegalArgumentException("Quantity must be positive");
        }

        Cart cart = findCart(userId);

        Product product = productRepository.findById(request.getProductId())
                .orElseThrow(() ->
                    new ResourceNotFoundException("Product not found"));

        if (!Boolean.TRUE.equals(product.getEnabled())) {
            throw new IllegalArgumentException("Product is disabled");
        }

        CartItem item = cartItemRepository
                .findByCart_CartIdAndProduct_ProductId(
                        cart.getCartId(), product.getProductId())
                .orElseGet(CartItem::new);

        item.setCart(cart);
        item.setProduct(product);

        int newQuantity = item.getQuantity() == null
                ? request.getQuantity()
                : item.getQuantity() + request.getQuantity();

        item.setQuantity(newQuantity);

        return mapToResponse(
                saveAndReturnCartItem(cartItemRepository.save(item)));
    }

    @Override
    @Transactional
    public CartResponse updateItem(Long userId, Long productId,
                                  CartItemRequest request) {

        if (request.getQuantity() == null || request.getQuantity() <= 0) {
            throw new IllegalArgumentException("Quantity must be positive");
        }

        Cart cart = findCart(userId);

        CartItem item = cartItemRepository
                .findByCart_CartIdAndProduct_ProductId(
                        cart.getCartId(), productId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Cart item not found"));

        item.setQuantity(request.getQuantity());

        cartItemRepository.save(item);

        return mapToResponse(cart);
    }
    @Override
    @Transactional
    public void removeItem(Long userId, Long productId) {

        Cart cart = findCart(userId);

        CartItem item = cartItemRepository
                .findByCart_CartIdAndProduct_ProductId(
                        cart.getCartId(), productId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Cart item not found"));

        cartItemRepository.delete(item);
    }

    @Override
    @Transactional
    public void clearCart(Long userId) {
        Cart cart = findCart(userId);
        cartItemRepository.deleteByCart_CartId(cart.getCartId());
    }

    private Cart findCart(Long userId) {

        userRepository.findById(userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("User not found"));

        return cartRepository.findByUser_UserId(userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Cart not found"));
    }

    private Cart saveAndReturnCartItem(CartItem item) {
        return item.getCart();
    }

    private CartResponse mapToResponse(Cart cart) {

        CartResponse response = new CartResponse();
        response.setCartId(cart.getCartId());

        List<CartItemResponse> items = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;

        for (CartItem item : cartItemRepository
                .findByCart_CartId(cart.getCartId())) {

            BigDecimal unitPrice = item.getProduct().getPrice();
            BigDecimal subtotal = unitPrice.multiply(
                    BigDecimal.valueOf(item.getQuantity()));

            CartItemResponse itemResponse = new CartItemResponse();
            itemResponse.setCartItemId(item.getCartItemId());
            itemResponse.setProductId(item.getProduct().getProductId());
            itemResponse.setProductName(item.getProduct().getProductName());
            itemResponse.setQuantity(item.getQuantity());
            itemResponse.setUnitPrice(unitPrice);
            itemResponse.setSubtotal(subtotal);

            items.add(itemResponse);
            total = total.add(subtotal);
        }

        response.setItems(items);
        response.setTotalAmount(total);

        return response;
    }
}
