package com.tradeportal.features.rfq.repository;

import com.tradeportal.features.rfq.entity.Bid;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface BidRepository extends JpaRepository<Bid, Integer> {
    List<Bid> findByRfqId(Integer rfqId);
}
