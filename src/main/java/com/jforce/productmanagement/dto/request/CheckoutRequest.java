
// CheckoutRequest.java
package com.jforce.productmanagement.dto.request;

import jakarta.validation.constraints.*;

public class CheckoutRequest {

	@NotNull(message = "Address ID is required")
	@Positive(message = "Address ID must be positive")
	private Long addressId;

	public Long getAddressId() {
		return addressId;
	}

	public void setAddressId(Long addressId) {
		this.addressId = addressId;
	}

    
}
