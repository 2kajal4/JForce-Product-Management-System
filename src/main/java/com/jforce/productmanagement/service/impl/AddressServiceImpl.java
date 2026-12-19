
package com.jforce.productmanagement.service.impl;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.jforce.productmanagement.dto.request.AddressRequest;
import com.jforce.productmanagement.dto.response.AddressResponse;
import com.jforce.productmanagement.entity.Address;
import com.jforce.productmanagement.entity.User;
import com.jforce.productmanagement.exception.ResourceNotFoundException;
import com.jforce.productmanagement.repository.AddressRepository;
import com.jforce.productmanagement.repository.UserRepository;
import com.jforce.productmanagement.service.AddressService;

@Service
public class AddressServiceImpl implements AddressService {

    private final AddressRepository addressRepository;
    private final UserRepository userRepository;

    public AddressServiceImpl(AddressRepository addressRepository,
                               UserRepository userRepository) {
        this.addressRepository = addressRepository;
        this.userRepository = userRepository;
    }

    @Override
    @Transactional
    public AddressResponse addAddress(Long userId, AddressRequest request) {

        User user = findUser(userId);

        Address address = new Address();
        address.setUser(user);

        copyRequest(address, request);

        if (Boolean.TRUE.equals(request.getDefaultAddress())) {
            makeDefaultAddress(userId);
            address.setDefaultAddress(true);
        }

        return mapToResponse(addressRepository.save(address));
    }

    @Override
    @Transactional
    public AddressResponse updateAddress(Long userId, Long addressId,
                                         AddressRequest request) {

        Address address = findAddress(userId, addressId);

        if (Boolean.TRUE.equals(request.getDefaultAddress())) {
            makeDefaultAddress(userId);
        }

        copyRequest(address, request);

        return mapToResponse(addressRepository.save(address));
    }

    @Override
    public AddressResponse getAddressById(Long userId, Long addressId) {

        Address address = addressRepository
                .findByAddressIdAndUser_UserId(addressId, userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Address not found"));

        return mapToResponse(address);
    }

    @Override
    public List<AddressResponse> getUserAddresses(Long userId) {
        findUser(userId);

        return addressRepository.findByUser_UserId(userId)
                .stream()
                .map(this::mapToResponse)
                .toList();
    }

    @Override
    @Transactional
    public void deleteAddress(Long userId, Long addressId) {
        addressRepository.delete(findAddress(userId, addressId));
    }

    private User findUser(Long userId) {
        return userRepository.findById(userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("User not found"));
    }

    private Address findAddress(Long userId, Long addressId) {
        return addressRepository
                .findByAddressIdAndUser_UserId(addressId, userId)
                .orElseThrow(() ->
                    new ResourceNotFoundException("Address not found"));
    }

    private void makeDefaultAddress(Long userId) {
        List<Address> addresses = addressRepository.findByUser_UserId(userId);

        for (Address address : addresses) {
            address.setDefaultAddress(false);
        }

        addressRepository.saveAll(addresses);
    }

    private void copyRequest(Address address, AddressRequest request) {
        address.setAddressLine(request.getAddressLine());
        address.setCity(request.getCity());
        address.setState(request.getState());
        address.setPincode(request.getPincode());
        address.setCountry(request.getCountry());
        address.setDefaultAddress(
                Boolean.TRUE.equals(request.getDefaultAddress()));
    }

    private AddressResponse mapToResponse(Address address) {
        AddressResponse response = new AddressResponse();
        response.setAddressId(address.getAddressId());
        response.setAddressLine(address.getAddressLine());
        response.setCity(address.getCity());
        response.setState(address.getState());
        response.setPincode(address.getPincode());
        response.setCountry(address.getCountry());
        response.setDefaultAddress(address.getDefaultAddress());
        return response;
    }
}
