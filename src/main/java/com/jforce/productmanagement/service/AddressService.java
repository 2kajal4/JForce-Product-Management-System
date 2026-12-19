package com.jforce.productmanagement.service;

import java.util.List;

import com.jforce.productmanagement.dto.request.AddressRequest;
import com.jforce.productmanagement.dto.response.AddressResponse;

public interface AddressService {

    AddressResponse addAddress(Long userId, AddressRequest request);

    AddressResponse updateAddress(Long userId, Long addressId, AddressRequest request);

    AddressResponse getAddressById(Long userId, Long addressId);

    List<AddressResponse> getUserAddresses(Long userId);

    void deleteAddress(Long userId, Long addressId);
}