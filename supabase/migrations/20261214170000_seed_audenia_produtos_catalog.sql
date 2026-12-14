-- Catálogo inicial da Audenia Produtos.
-- Os preços e descrições foram copiados do catálogo que estava em index.html.
-- O stock é inicializado em zero porque as quantidades físicas ainda não foram confirmadas.
begin;

insert into audenia_produtos.categorias (nome, descricao, ativo)
values
 ('Arroz, Ginguba & Milhos','Grãos, arroz, ginguba e variedades de milho.',true),
 ('Feijões','Variedades de feijão para consumo e revenda.',true),
 ('Farinhas','Farinhas tradicionais para preparação de refeições.',true)
on conflict (nome) do update
set descricao=excluded.descricao, ativo=true, atualizado_em=now();

insert into audenia_produtos.produtos
 (categoria_id,nome,descricao,sku,preco,quantidade_stock,imagem_principal_url,ativo,destaque)
values
 ((select id from audenia_produtos.categorias where nome='Arroz, Ginguba & Milhos'),'Arroz','Arroz selecionado a 750 Kzs/kg com ótimo rendimento para casa, eventos e revenda.','AUD-01',750,0,'https://images.pexels.com/photos/36346844/pexels-photo-36346844.jpeg?auto=compress&cs=tinysrgb&w=900',true,false),
 ((select id from audenia_produtos.categorias where nome='Feijões'),'Feijão Preto','Feijão preto de qualidade para pratos saborosos e refeições nutritivas.','AUD-02',1300,0,'https://images.pexels.com/photos/31672561/pexels-photo-31672561.jpeg?auto=compress&cs=tinysrgb&w=900',true,false),
 ((select id from audenia_produtos.categorias where nome='Feijões'),'Feijão Catarina','Feijão Catarina rajado encarnado, cremoso e muito procurado para festas e família.','AUD-03',1400,0,'https://amoragranel.pt/236-thickbox_default/feijao-catarino.jpg',true,false),
 ((select id from audenia_produtos.categorias where nome='Feijões'),'Feijão Macundi','Feijão Macundi creme com olho escuro, cozedura prática e excelente rendimento.','AUD-04',950,0,'https://images.pexels.com/photos/36285397/pexels-photo-36285397.jpeg?auto=compress&cs=tinysrgb&w=900',true,false),
 ((select id from audenia_produtos.categorias where nome='Feijões'),'Feijão Manteiga','Feijão Manteiga graúdo e macio para refeições especiais e cabazes de excelência.','AUD-05',1700,0,'https://images.pexels.com/photos/5228850/pexels-photo-5228850.jpeg?auto=compress&dpr=1&w=900',true,false),
 ((select id from audenia_produtos.categorias where nome='Feijões'),'Feijão Pinto (Espera Cunhado Nacional)','Feijão Pinto nacional rajado com sabor autêntico e caldo encorpado.','AUD-06',1200,0,'https://images.pexels.com/photos/6316673/pexels-photo-6316673.jpeg?auto=compress&dpr=1&w=900',true,false),
 ((select id from audenia_produtos.categorias where nome='Arroz, Ginguba & Milhos'),'Ginguba','Ginguba selecionada para torrar, molhos, petiscos caseiros e revenda.','AUD-07',2500,0,'https://www.bharatmart.co.ao/storage/91phyihgpml.jpg',true,false),
 ((select id from audenia_produtos.categorias where nome='Arroz, Ginguba & Milhos'),'Milho de Cachupa','Milho de cachupa firme e selecionado para pratos tradicionais e encontros.','AUD-08',600,0,'https://cdn.lojasonlinectt.pt/usercontent/edimara/media/images/6442baf-115752-milho-cachupa-500gr.png',true,false),
 ((select id from audenia_produtos.categorias where nome='Arroz, Ginguba & Milhos'),'Milho Pipoca','Milho pipoca selecionado para aniversários, festas e revenda.','AUD-09',1200,0,'https://www.dafoods.com.br/media/catalog/product/cache/1/image/9df78eab33536d5fb8d27136e95/m/i/milho_pipoca.jpg',true,false),
 ((select id from audenia_produtos.categorias where nome='Farinhas'),'Farinha de Malanje','Farinha de Malanje a 500 Kzs/kg para funje tradicional e consumo diário.','AUD-10',500,0,'https://nutripedia.pt/assets/product/9649/image.png',true,false),
 ((select id from audenia_produtos.categorias where nome='Farinhas'),'Farinha Musseke','Farinha Musseke de qualidade com sabor tradicional para a mesa da família.','AUD-11',900,0,'https://d15jff3yndnak8.cloudfront.net/images/detailed/17/farinha.jpg?t=1629972729',true,false)
on conflict (sku) do update
set categoria_id=excluded.categoria_id,
    nome=excluded.nome,
    descricao=excluded.descricao,
    preco=excluded.preco,
    imagem_principal_url=excluded.imagem_principal_url,
    ativo=true,
    atualizado_em=now();

commit;
