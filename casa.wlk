object casa {
	var cuentaBancaria = cuentaCorriente
	var gastoTotalDelMes = 0 
	const viveres = vivere
	const reparaciones = reparacion
	var estrategia = full
	
	method cuentaBancaria() = cuentaBancaria
	method cuentaBancaria(_cuentaBancaria){cuentaBancaria = _cuentaBancaria}
	
	method gastoTotalDelMes() = gastoTotalDelMes
	
	method estrategia() = estrategia
	method estrategia(_estrategia){estrategia = _estrategia}
	
	method gasto(cantidadAGastar){
		cuentaBancaria.extraer(cantidadAGastar)
		gastoTotalDelMes += cantidadAGastar
	}
	
	method cambioDeMes(){
		estrategia.realizarMantenimiento(self)
		gastoTotalDelMes = 0
	}
	
	method saldoCuentaBancaria() = self.cuentaBancaria().saldo()
	
	
	//metodos de casa sobre los objetos reparacion y vivere:
	
	method estaEnOrden() = !self.hayReparacionesQueHacer() && self.haySuficientesViveres()
	
	method haySuficientesViveres() = viveres.hayViveresSuficientes()

	method cantidadOcupadaDeViveres() = viveres.capacidadOcupadaDeViveres()
	
	method comprarViveres(porcentajeAComprar, calidad){
		self.validarCompraDeViveres(porcentajeAComprar)
		self.gasto(viveres.montoDeLaCompra(porcentajeAComprar, calidad))
		viveres.comprar(porcentajeAComprar)
	}
	method validarCompraDeViveres(porcentajeAComprar) = viveres.validarCompraDeViveres(porcentajeAComprar)
	
	method hayReparacionesQueHacer() = reparaciones.hayReparaciones()
	method costoDeReparaciones() = reparaciones.montoDeReparaciones()
	
	method romper(precioDeLoRompido){
		reparaciones.romperAlgo(precioDeLoRompido)
	}
	method hacerReparaciones(){
		self.gasto(reparaciones.montoDeReparaciones())
		reparaciones.realizarReparaciones()
	}
}

object cuentaCorriente{
	var saldo = 0
	method saldo() = saldo
	method saldo(_saldo){
		saldo = _saldo
	}
	
	method depositar(cantidadADepositar){
		saldo += cantidadADepositar
	}
	method extraer(cantidadAExtraer){
		saldo -= cantidadAExtraer
	}
}

object cuentaDeGastoDeMantenimiento{
	var saldo = 0
	var costoPorOperacion = 0
	
	method saldo() = saldo
	method saldo(_saldo){
		saldo = _saldo
	}
	
	method costoPorOperacion(_costoPorOperacion){
		costoPorOperacion = _costoPorOperacion
	}
	
	method extraer(cantidadAExtraer){
		saldo -= cantidadAExtraer
	}
	
	method depositar(cantidadADepositar){
		self.validarDeposito(cantidadADepositar)
		saldo += cantidadADepositar - costoPorOperacion
	}
	
	method validarDeposito(cantidadADepositar){
		if(cantidadADepositar <= costoPorOperacion){
			self.error("No se puede depositar un monto menor o igual al costo por operación, tu saldo queda en: $" ++ self.saldo())
		}
	}
}

//ejercicio 2:
object cuentaCombinada{
	var cuentaPrimaria = cuentaCorriente
	var cuentaSecundaria = cuentaDeGastoDeMantenimiento
	
	method saldo() = 0.max(cuentaPrimaria.saldo()) + 0.max(cuentaSecundaria.saldo())
	
	method cuentaPrimaria(_cuentaPrimaria)  {cuentaPrimaria = _cuentaPrimaria}
	method cuentaSecundaria(_cuentaSecundaria)  {cuentaSecundaria = _cuentaSecundaria}
	
	method depositar(cantidadADepositar){
		cuentaPrimaria.depositar(cantidadADepositar)
	}
	
	method extraer(cantidadAExtraer){
		self.validarExtraccion(cantidadAExtraer)
		
		if(cuentaPrimaria.saldo() >= cantidadAExtraer){
			cuentaPrimaria.extraer(cantidadAExtraer)
		}else{
			cuentaSecundaria.extraer(cantidadAExtraer - 0.max(cuentaPrimaria.saldo()))
			cuentaPrimaria.saldo(0.min(cuentaPrimaria.saldo()))
		}
	}
	
	method validarExtraccion(cantidadAExtraer){
		if(self.saldo() < cantidadAExtraer){
			self.error("No es posible extraer: $"++ cantidadAExtraer ++" debido a que supera al saldo que hay en la cuenta Combinada.")
		}
	}
}

//ejercicio 3:
object vivere{
	var capacidadOcupadaDeViveres = 0
	
	method capacidadOcupadaDeViveres() = capacidadOcupadaDeViveres
	method capacidadOcupadaDeViveres(_capacidadOcupadaDeViveres)  {capacidadOcupadaDeViveres = _capacidadOcupadaDeViveres}
	
	
	method comprar(porcentajeAComprar){
		self.validarCompraDeViveres(porcentajeAComprar)
		capacidadOcupadaDeViveres += porcentajeAComprar
	}
	
	method validarCompraDeViveres(porcentajeAComprar){
		if(capacidadOcupadaDeViveres + porcentajeAComprar > 100){
			self.error("No se puede comprar un porcentaje de viveres que supere el 100% de viveres en la casa.")
		}
	}
	
	method montoDeLaCompra(porcentajeAComprar, calidad) = porcentajeAComprar * calidad
	method hayViveresSuficientes() = self.capacidadOcupadaDeViveres() >= 40
}

object reparacion{
	var montoDeReparaciones = 0
	
	method montoDeReparaciones() = montoDeReparaciones
	
	
	method romperAlgo(precioDeLoRompido){
		montoDeReparaciones += precioDeLoRompido
	}

	method hayReparaciones() = self.montoDeReparaciones() > 0

	method realizarReparaciones(){
		montoDeReparaciones = 0
	}
}

//Ejercicio 4: Estrategias de Mantenimiento
object minimoEIndispensable{
	var calidadDeViveres = 1
	
	method calidadDeViveres() = calidadDeViveres
	method calidadDeViveres(_calidadDeViveres) {calidadDeViveres = _calidadDeViveres}
	method cantidadDeViveresAComprar(casa) = 40 - casa.cantidadOcupadaDeViveres()
	
	method realizarMantenimiento(casa){
		if(! casa.haySuficientesViveres()){
			casa.comprarViveres(self.cantidadDeViveresAComprar(casa), self.calidadDeViveres())
		}
	}
}

object full{
	method realizarMantenimiento(casa){
		if(casa.estaEnOrden()){
			casa.comprarViveres(100 - 100.min(casa.cantidadOcupadaDeViveres()), self.calidadDeViveresAComprar())
		}else{
			casa.comprarViveres(40 - 40.min(casa.cantidadOcupadaDeViveres()), self.calidadDeViveresAComprar())
			self.hacerReparacionesSiHayYAlcanzaSaldo(casa)
		}
	}
	
	method calidadDeViveresAComprar() = 5

	method hacerReparacionesSiHayYAlcanzaSaldo(casa){
		if(casa.hayReparacionesQueHacer() && casa.saldoCuentaBancaria() >= casa. costoDeReparaciones()){
			casa.hacerReparaciones()
		}
	}
}