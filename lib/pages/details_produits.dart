import 'package:flutter/material.dart';

class DetailsProduits extends StatefulWidget { 
  @override
  State<DetailsProduits> createState(){
    return _DetailsProduits();
  }
}

class _DetailsProduits extends State<DetailsProduits>{
  int quantite=1; 
  int prix=299;

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar:AppBar(
        title: Text("Details du produit"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [ 
            Image.network(
                "https://docs.flutter.dev/assets/images/dash/dash-fainting.gif",
                width: 200,
                height:200,
                fit: BoxFit.contain,
              ),
              SizedBox(height:20),
            Text(
              "Casque Bluetooth",
              style: TextStyle( 
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "299 DH",
              style: TextStyle( 
                fontSize:22,
                color:Colors.purple,
              ),
            ),
            Text(
              "Casque sans fil avec une excellente qualité sonore. ",
            ),
            SizedBox(height:20),

            ElevatedButton(
              onPressed: (){ 
                print("Produit ajoute au panier !");
              },
              child: Text("Ajouter au panier"),
            ),
            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:[ 
                Text("Quantite : "),

                IconButton(
                  onPressed: (){ 
                    setState(() { 
                      if(quantite >1){ 
                        quantite--;
                      }
                    });

                  },
                  icon: Icon(Icons.remove),
                ),
                Text("$quantite"),

                IconButton(
                  onPressed: (){
                    setState((){ 
                      quantite++;
                    });
                  },
                  icon: Icon(Icons.add),
                ),
              ],
            ),

            SizedBox(height:20),

            Text(
              "Prix total : ${quantite * prix}DH",
              style: TextStyle( 
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color:Colors.purple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}