
package com.jforce.productmanagement.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import com.jforce.productmanagement.dto.request.AddressRequest;
import com.jforce.productmanagement.dto.response.AddressResponse;
import com.jforce.productmanagement.security.CustomUserDetails;
import com.jforce.productmanagement.service.AddressService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/user/addresses")
public class AddressController {

    private final AddressService addressService;

    public AddressController(AddressService addressService) {
        this.addressService = addressService;
    }

    @PostMapping
    public ResponseEntity<AddressResponse> addAddress(
            @AuthenticationPrincipal CustomUserDetails user,
            @Valid @RequestBody AddressRequest request) {

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(addressService.addAddress(user.getUserId(), request));
    }

    @PutMapping("/{addressId}")
    public ResponseEntity<AddressResponse> updateAddress(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long addressId,
            @Valid @RequestBody AddressRequest request) {

        return ResponseEntity.ok(
                addressService.updateAddress(
                        user.getUserId(), addressId, request));
    }

    @GetMapping
    public ResponseEntity<List<AddressResponse>> getUserAddresses(
            @AuthenticationPrincipal CustomUserDetails user) {

        return ResponseEntity.ok(
                addressService.getUserAddresses(user.getUserId()));
    }

    @GetMapping("/{addressId}")
    public ResponseEntity<AddressResponse> getAddressById(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long addressId) {

        return ResponseEntity.ok(
                addressService.getAddressById(
                        user.getUserId(), addressId));
    }

    @DeleteMapping("/{addressId}")
    public ResponseEntity<String> deleteAddress(
            @AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long addressId) {

        addressService.deleteAddress(user.getUserId(), addressId);

        return ResponseEntity.ok("Address deleted successfully");
    }
}
