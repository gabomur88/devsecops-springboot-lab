package lab;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.Map;

@RestController
public class ProductoController {

    @GetMapping("/api/productos")
    public Map<String, Object> getProductos() {
        return Map.of(
            "servicio", "producto-service",
            "id", 1
        );
    }
}
