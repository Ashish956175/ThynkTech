package com.tradeportal.features.orders.repository;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.orders.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface OrderRepository extends JpaRepository<Order, Integer> {
    List<Order> findByBuyer(User buyer);

    List<Order> findBySeller(User seller);
}
