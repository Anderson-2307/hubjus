package br.com.hubjus.controller;


import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class TestController {

	@GetMapping("/teste")
    public String teste() {
        return "HubJus Pro está rodando 🚀";
    }
	
}
