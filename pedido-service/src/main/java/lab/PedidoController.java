package lab;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Map;

@RestController
public class PedidoController {

    @GetMapping("/api/pedidos")
    public Map<String, Object> getPedidos() {
        return Map.of(
            "servicio", "pedido-service",
            "id", 1
        );
    }
}
