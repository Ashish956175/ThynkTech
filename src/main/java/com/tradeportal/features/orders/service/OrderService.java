package com.tradeportal.features.orders.service;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.repository.ProductRepository;
import com.tradeportal.features.orders.entity.Order;
import com.tradeportal.features.orders.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.List;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public Order placeOrder(Integer productId, Integer quantity, String buyerEmail) {
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new RuntimeException("Product not found"));

        User buyer = userRepository.findByEmail(buyerEmail)
                .orElseThrow(() -> new RuntimeException("Buyer not found"));

        Order order = Order.builder()
                .buyer(buyer)
                .seller(product.getSeller())
                .product(product)
                .quantity(quantity)
                .totalAmount(product.getPrice() * quantity)
                .status(Order.OrderStatus.PENDING)
                .createdAt(new Date())
                .build();

        return orderRepository.save(order);
    }

    public List<Order> getOrdersByBuyer(String email) {
        User buyer = userRepository.findByEmail(email).orElseThrow();
        return orderRepository.findByBuyer(buyer);
    }

    public List<Order> getOrdersBySeller(String email) {
        User seller = userRepository.findByEmail(email).orElseThrow();
        return orderRepository.findBySeller(seller);
    }

    public Order updateOrderStatus(Integer orderId, Order.OrderStatus status) {
        Order order = orderRepository.findById(orderId).orElseThrow();
        order.setStatus(status);
        return orderRepository.save(order);
    }
}
