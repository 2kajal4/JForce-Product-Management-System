
// UserRoleUpdateRequest.java
package com.jforce.productmanagement.dto.request;

import jakarta.validation.constraints.*;

public class UserRoleUpdateRequest {

	@NotBlank(message = "Role name is required")
	private String roleName;

	public String getRoleName() {
		return roleName;
	}

	public void setRoleName(String roleName) {
		this.roleName = roleName;
	}

    
}
