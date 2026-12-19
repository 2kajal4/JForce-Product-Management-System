
package com.jforce.productmanagement.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.security.web.csrf.CsrfTokenRequestAttributeHandler;
import jakarta.servlet.DispatcherType;

import com.jforce.productmanagement.security.CustomUserDetailsService;

@Configuration
@EnableMethodSecurity
public class SecurityConfig {

    private final CustomUserDetailsService userDetailsService;

    public SecurityConfig(CustomUserDetailsService userDetailsService) {
        this.userDetailsService = userDetailsService;
    }

    // PASSWORD ENCODER
    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    // AUTHENTICATION PROVIDER
    @Bean
    DaoAuthenticationProvider authenticationProvider() {

        DaoAuthenticationProvider provider =
                new DaoAuthenticationProvider(userDetailsService);

        provider.setPasswordEncoder(passwordEncoder());

        return provider;
    }

    // SECURITY FILTER CHAIN
    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http)
            throws Exception {

        http
            // CSRF CONFIGURATION
            .csrf(csrf -> csrf
                .csrfTokenRepository(
                    CookieCsrfTokenRepository.withHttpOnlyFalse()
                )
                .csrfTokenRequestHandler(
                    new CsrfTokenRequestAttributeHandler()
                )
            )

            // AUTHORIZATION
            .authenticationProvider(authenticationProvider())
            .authorizeHttpRequests(auth -> auth
            		.dispatcherTypeMatchers(
            			    DispatcherType.FORWARD,
            			    DispatcherType.ERROR
            			).permitAll()

            		.requestMatchers(
            			    "/login",
            			    "/register",
            			    "/error",
            			    "/error/**",
            			    "/css/**",
            			    "/js/**",
            			    "/images/**",
            			    "/api/auth/**",
            			    "/api/csrf"
            			).permitAll()

                .requestMatchers("/api/super-admin/**")
                    .hasRole("SUPER_ADMIN")

                .requestMatchers("/super-admin/**")
                    .hasRole("SUPER_ADMIN")

                .requestMatchers("/api/admin/**")
                    .hasAnyRole("ADMIN", "SUPER_ADMIN")

                .requestMatchers("/admin/**")
                    .hasAnyRole("ADMIN", "SUPER_ADMIN")

                .requestMatchers("/api/user/**")
                    .hasAnyRole("USER", "ADMIN", "SUPER_ADMIN")

                .requestMatchers("/user/**")
                    .hasAnyRole("USER", "ADMIN", "SUPER_ADMIN")

                .anyRequest().authenticated()
            )

            // FORM LOGIN
            .formLogin(form -> form
            	    .loginPage("/login")
            	    .loginProcessingUrl("/login")
            	    .usernameParameter("email")
            	    .passwordParameter("password")
            	    .successHandler((request, response, authentication) -> {

            	        boolean isSuperAdmin = authentication.getAuthorities()
            	                .stream()
            	                .anyMatch(a -> a.getAuthority().equals("ROLE_SUPER_ADMIN"));

            	        boolean isAdmin = authentication.getAuthorities()
            	                .stream()
            	                .anyMatch(a -> a.getAuthority().equals("ROLE_ADMIN"));

            	        if (isSuperAdmin) {
            	            response.sendRedirect("/super-admin/dashboard");
            	        } else if (isAdmin) {
            	            response.sendRedirect("/admin/dashboard");
            	        } else {
            	            response.sendRedirect("/dashboard");
            	        }
            	    })
            	    .failureUrl("/login?error=true")
            	    .permitAll()
            	)

            // LOGOUT
            .logout(logout -> logout
                .logoutUrl("/logout")
                .logoutSuccessUrl("/login?logout=true")
                .invalidateHttpSession(true)
                .deleteCookies("JSESSIONID")
                .permitAll()
            );

        return http.build();
    }
}
