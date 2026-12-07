"""Create explicitly fictional demonstration data; never supermarket observations."""
from pathlib import Path
from datetime import date
import json

PREFIX = 'demo-provenza-'

def dataset():
    today = date.today().isoformat()
    products = []
    for key, name, unit, content, price, usable in [
        ('tortilla', 'Tortilla de maíz', 'g', '1000', '30', '1'),
        ('tomate', 'Tomate verde', 'g', '1000', '35', '0.95'),
        ('cebolla', 'Cebolla', 'g', '1000', '28', '0.9'),
        ('aceite', 'Aceite vegetal', 'ml', '1000', '45', '1'),
        ('crema', 'Crema', 'ml', '1000', '75', '1'),
        ('queso', 'Queso fresco', 'g', '1000', '120', '1'),
        ('pollo', 'Pollo', 'g', '1000', '105', '0.95'),
        ('sal', 'Sal', 'g', '1000', '20', '1'),
        ('arroz', 'Arroz salvaje', 'g', '1000', '135', '1'),
        ('limon', 'Limón', 'g', '1000', '40', '0.8'),
        ('agua', 'Agua', 'ml', '20000', '50', '1'),
        ('azucar', 'Azúcar', 'g', '1000', '32', '1'),
    ]:
        pid = PREFIX + 'product-' + key
        price_id = PREFIX + 'price-' + key
        products.append(dict(id=pid, name=name+' · DEMO', brand='Marca ficticia',
            supplier='Proveedor ficticio DEMO', unit=unit, content=content,
            packs='1', yield_=usable, priceId=price_id, prices=[dict(
                id=price_id, amount=price, date=today, source='Estimación',
                note='Dato ficticio, sin referencia a precio real de tienda',
                freeReason='', location='', channel='DEMO')]))
        products[-1]['yield'] = products[-1].pop('yield_')

    def ingredient(key, quantity, unit, kind='product'):
        return dict(kind=kind, ref=PREFIX+kind+'-'+key, quantity=quantity, unit=unit)

    def recipe(key, name, kind, output, unit, price, extra, lines, preparation):
        return dict(id=PREFIX+'recipe-'+key, name=name+' · DEMO', type=kind,
            portions='10', output=output, unit=unit, price=price, tax='0.16',
            contingency='0.05', extra=extra, target='0.30', lines=lines,
            preparation='DEMO FICTICIA. '+preparation)

    recipes = [
        recipe('arroz-salvaje', 'Arroz salvaje', 'Subreceta', '1000', 'g', '0', '0', [
            ingredient('arroz','250','g'), ingredient('agua','700','ml'),
            ingredient('cebolla','100','g'), ingredient('aceite','20','ml'),
            ingredient('sal','5','g')],
            'Cocer el arroz y registrar 1000 g de rendimiento final para este ejemplo.'),
        recipe('chilaquiles', 'Chilaquiles con pollo', 'Alimento', '10', 'pieza', '95', '20', [
            ingredient('tortilla','1200','g'), ingredient('tomate','1000','g'),
            ingredient('cebolla','150','g'), ingredient('aceite','100','ml'),
            ingredient('crema','300','ml'), ingredient('queso','200','g'),
            ingredient('pollo','1000','g'), ingredient('sal','20','g')],
            'Preparar salsa, agregar tortilla y servir con pollo, crema y queso. Lote de 10 porciones.'),
        recipe('pollo-arroz', 'Pollo con arroz salvaje', 'Alimento', '10', 'pieza', '110', '20', [
            ingredient('pollo','1800','g'),
            ingredient('arroz-salvaje','1000','g','recipe'),
            ingredient('aceite','50','ml'), ingredient('sal','10','g')],
            'Usar 1000 g de la subreceta Arroz salvaje para acompañar 10 porciones de pollo.'),
        recipe('limonada', 'Limonada', 'Bebida', '5000', 'ml', '35', '20', [
            ingredient('limon','800','g'), ingredient('agua','4000','ml'),
            ingredient('azucar','350','g')],
            'Preparar 5 litros para este ejemplo y dividir en 10 porciones. El precio es neto, antes de impuesto.'),
    ]
    month = today[:7]
    expenses = [dict(id=PREFIX+'expense-'+str(i), name=name+' · DEMO',
        category=category, amount=amount, month=month, kind='fixed')
        for i,(name,category,amount) in enumerate([
            ('Renta','Renta','15000'), ('Luz fija','Luz (parte fija)','2800'),
            ('Agua fija','Agua (parte fija)','700'), ('Gas fijo','Gas (parte fija)','2300'),
            ('Internet','Internet','800'), ('Limpieza','Limpieza','1500'),
            ('Mantenimiento','Otro','900'), ('Administración','Administración','2000'),
        ])]
    employees = [dict(id=PREFIX+'employee-'+str(i), name=name+' · DEMO', role=role,
        gross=gross, charges=charges, provision=provision,
        source='Importes ficticios para presupuesto; no cálculo de cuotas o impuestos', complete=False)
        for i,(name,role,gross,charges,provision) in enumerate([
            ('Puesto cocina','Cocina','18000','4500','1000'),
            ('Puesto caja','Caja / barra','12500','3125','700'),
        ])]
    return dict(schema=1, revision=0, settings=dict(name='Provenza · DEMO FICTICIA',
        state='',city='',cp='',month=month,days='25',goal='15000',completeExpenses=False),
        products=products, recipes=recipes, expenses=expenses, employees=employees,
        sales=[],quotes=[],events=[],
        demo=dict(fictional=True, prefix=PREFIX,
            source='Estructura de Provenza 2.1; ingredientes, cantidades, precios y personal ficticios',
            sourceUrl='https://docs.google.com/spreadsheets/d/1bQwPADyApM-J64awfClsgU7ySLSpGXCRg23IgNsMOkU/edit'))

if __name__ == '__main__':
    import sys
    target = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'provenza-demo.json'
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_text(json.dumps(dataset(),ensure_ascii=False,indent=2),encoding='utf-8')
    print(target.resolve())
