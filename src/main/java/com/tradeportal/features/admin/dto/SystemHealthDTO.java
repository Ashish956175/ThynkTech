package com.tradeportal.features.admin.dto;

import lombok.Builder;
import lombok.Data;

@Data
@Builder
public class SystemHealthDTO {
    private long totalMemory;
    private long freeMemory;
    private int activeThreads;
    private boolean dbConnected;
    private String uptime;
    private long totalUsers;
    private long pendingVerifications;
}
