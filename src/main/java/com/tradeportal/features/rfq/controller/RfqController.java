package com.tradeportal.features.rfq.controller;

import com.tradeportal.features.rfq.entity.Bid;
import com.tradeportal.features.rfq.entity.Rfq;
import com.tradeportal.features.rfq.repository.BidRepository;
import com.tradeportal.features.rfq.repository.RfqRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/v1/rfqs")
@RequiredArgsConstructor
public class RfqController {

    private final RfqRepository rfqRepository;
    private final BidRepository bidRepository;

    @PostMapping
    public ResponseEntity<Rfq> createRfq(@RequestBody Rfq rfq) {
        // In a real app, we would use SecurityContext to set the buyer
        // For now, we expect the frontend to pass a valid buyer object or ID
        return ResponseEntity.ok(rfqRepository.save(rfq));
    }

    @GetMapping("/open")
    public List<Rfq> getOpenRfqs() {
        return rfqRepository.findByStatus(Rfq.RfqStatus.OPEN);
    }

    @GetMapping("/{id}")
    public Rfq getRfq(@PathVariable Integer id) {
        return rfqRepository.findById(id).orElseThrow();
    }

    @GetMapping("/buyer/{buyerId}")
    public List<Rfq> getRfqsByBuyer(@PathVariable Integer buyerId) {
        return rfqRepository.findByBuyerId(buyerId);
    }

    @PostMapping("/{rfqId}/bids")
    public ResponseEntity<Bid> submitBid(@PathVariable Integer rfqId, @RequestBody Bid bid) {
        Rfq rfq = rfqRepository.findById(rfqId).orElseThrow();
        bid.setRfq(rfq);
        bid.setCreatedAt(LocalDateTime.now());
        return ResponseEntity.ok(bidRepository.save(bid));
    }

    @GetMapping("/{rfqId}/bids")
    public ResponseEntity<List<Bid>> getBidsForRfq(@PathVariable Integer rfqId) {
        return ResponseEntity.ok(bidRepository.findByRfqId(rfqId));
    }
}
