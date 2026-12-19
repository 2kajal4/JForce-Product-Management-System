
// ProductRequest.java
package com.jforce.productmanagement.dto.request;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public class ProductRequest {

	@NotBlank(message = "Product name is required")
	private String productName;

	@NotNull(message = "Price is required")
	@DecimalMin(value = "0.01", message = "Price must be greater than zero")
	private BigDecimal price;

	@NotNull(message = "Category ID is required")
	@Positive(message = "Category ID must be positive")
	private Long categoryId;

	@NotNull(message = "Available quantity is required")
	@PositiveOrZero(message = "Quantity cannot be negative")
	private Integer availableQuantity;
    
    private String description;

	public String getProductName() {
		return productName;
	}

	public void setProductName(String productName) {
		this.productName = productName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public BigDecimal getPrice() {
		return price;
	}

	public void setPrice(BigDecimal price) {
		this.price = price;
	}

	public Long getCategoryId() {
		return categoryId;
	}

	public void setCategoryId(Long categoryId) {
		this.categoryId = categoryId;
	}

	public Integer getAvailableQuantity() {
		return availableQuantity;
	}

	public void setAvailableQuantity(Integer availableQuantity) {
		this.availableQuantity = availableQuantity;
	}

    
}
