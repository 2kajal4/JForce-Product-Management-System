
// CategoryRequest.java
package com.jforce.productmanagement.dto.request;

import jakarta.validation.constraints.*;
public class CategoryRequest {

	@NotBlank(message = "Category name is required")
	private String categoryName;

    private String description;

	public String getCategoryName() {
		return categoryName;
	}

	public void setCategoryName(String categoryName) {
		this.categoryName = categoryName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

   
}
