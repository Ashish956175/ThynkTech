package com.tradeportal.features.orders.controller;

import com.tradeportal.features.orders.entity.Order;
import com.tradeportal.features.orders.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @PostMapping("/place")
    public ResponseEntity<Order> placeOrder(
            @RequestParam Integer productId,
            @RequestParam Integer quantity,
            @AuthenticationPrincipal UserDetails userDetails) {
        return ResponseEntity.ok(orderService.placeOrder(productId, quantity, userDetails.getUsername()));
    }

    @GetMapping("/history/buyer")
    public List<Order> getBuyerOrders(@AuthenticationPrincipal UserDetails userDetails) {
        return orderService.getOrdersByBuyer(userDetails.getUsername());
    }

    @GetMapping("/history/seller")
    public List<Order> getSellerOrders(@AuthenticationPrincipal UserDetails userDetails) {
        return orderService.getOrdersBySeller(userDetails.getUsername());
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<Order> updateStatus(
            @PathVariable Integer id,
            @RequestParam Order.OrderStatus status) {
        return ResponseEntity.ok(orderService.updateOrderStatus(id, status));
    }
}
