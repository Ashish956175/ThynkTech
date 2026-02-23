package com.tradeportal.features.rfq.repository;

import com.tradeportal.features.rfq.entity.Rfq;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface RfqRepository extends JpaRepository<Rfq, Integer> {
    List<Rfq> findByStatus(Rfq.RfqStatus status);

    List<Rfq> findByLocationContainingIgnoreCase(String location);

    List<Rfq> findByBuyerId(Integer buyerId);
}
