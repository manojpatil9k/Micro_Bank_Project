package com.banking.transaction.client;

import com.banking.transaction.dto.AccountDTO;
import com.banking.transaction.dto.BalanceUpdateRequest;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;

import java.util.List;

@FeignClient(name = "account-service")
public interface AccountServiceClient {

    @GetMapping("/number/{accountNumber}")
    AccountDTO getAccountByNumber(@PathVariable("accountNumber") String accountNumber);

    @GetMapping("/user/{userId}")
    List<AccountDTO> getAccountsByUserId(@PathVariable("userId") Long userId);

    @PutMapping("/update-balance")
    AccountDTO updateBalance(@RequestBody BalanceUpdateRequest request);
}
