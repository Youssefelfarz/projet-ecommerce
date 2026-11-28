import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class DetailsProduits extends StatefulWidget { 
  @override
  State<DetailsProduits> createState(){
    return _DetailsProduits();
  }
}

class _DetailsProduits extends State<DetailsProduits>{
  int quantite=1; 
  int prix=149;
  String couleurChoisie='Blanc';
  String tailleChoisie ="M";
  final messageController = TextEditingController();
  final ImagePicker picker = ImagePicker();
    XFile? imageChoisie;
    Uint8List? imageBytes;
    Future<void> choisirImage() async{ 
      final XFile? image=await picker.pickImage( 
        source: ImageSource.gallery,
      );

      if(image != null){
        final bytes = await image.readAsBytes();
        if(!mounted) return;
        setState((){ 
          imageChoisie = image;
          imageBytes = bytes;
        });
      }
  }
  @override
      void dispose(){
        messageController.dispose();
        super.dispose();
      }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: Color(0xFFFDF8F4) ,
      appBar:AppBar(
        title: Text("Details du produit"),
          backgroundColor: Color(0xFFFDF8F4),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
           child:Center(
            child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600),
            child: Column(
    
          mainAxisAlignment: MainAxisAlignment.center,

          children: [ 
            Image.network(
                "assets/images/tshirt.png",
                width: 200,
                height:200,
                fit: BoxFit.contain,
              ),
              SizedBox(height: 20),

              Text(
                "Ajouter un message personnalise :",
                style: TextStyle( 
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),

              Padding (
                padding:EdgeInsets.all(15),
                child: TextField(
                  controller:messageController,
                  maxLength:50,
                  decoration:InputDecoration( 
                    labelText:"Votre message",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (valeur){ 
                    setState((){});
                  },
                ),
              ),
              SizedBox(height:20),
            
          Text(
               "T-shirt personnalisé",
                style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
               ),
             ),

            Text(
                "$prix DH",
                style: TextStyle(
                fontSize: 22,
                color: Colors.purple,
              ),
               ),

            Text(
                  "Personnalisez votre T-shirt avec votre propre photo ou design.",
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
            SizedBox(height:20),
            Text(
              "Choisissez une couleur :",
              style: TextStyle( 
                fontSize :18,
                fontWeight: FontWeight.bold,
              ),
             ),

             DropdownButton<String>(
              value: couleurChoisie,


              items: ["Blanc","Noir","Rose","Bleu"].map((couleur){
                return DropdownMenuItem<String>( 
                  value: couleur,
                  child: Text(couleur),
                );
               }).toList(),

               onChanged: (nouvelleCouleur){ 
                if(nouvelleCouleur != null){ 
                  setState((){ 
                    couleurChoisie = nouvelleCouleur;
                  });
                }
               },

             ),
             SizedBox(height :20),

             Text(
              "choisissez une taille : ",
              style:TextStyle( 
                fontSize:18,
                fontWeight:FontWeight.bold,
              ),
             ),
             DropdownButton<String>(
              value: tailleChoisie,

              items: ["S","M","L","XL"].map((taille){ 
                return DropdownMenuItem<String>(
                  value: taille,
                  child: Text(taille),

                );
              }).toList(),

              onChanged: (nouvelleTaille){ 
                if(nouvelleTaille != null){ 
                  setState((){
                    tailleChoisie = nouvelleTaille;
                  });
                }
              },
             ),
             SizedBox(height: 20),

             Text( 
              "Ajouter votre photo ou design : ",
              style:TextStyle( 
                fontSize:18,
                fontWeight:FontWeight.bold,
              ),
             ),
             SizedBox(height:10),

             ElevatedButton(
              onPressed: choisirImage,
              child : Text("Choisir une image "),
             ),
             if(imageChoisie != null)
               Text("Image selectionnee : ${imageChoisie!.name}"),

               SizedBox(height: 10),

               if(imageBytes != null)

               Image.memory(
                imageBytes!,
                width: 200,
                height: 200,
                fit: BoxFit.contain,
               ),
               SizedBox(height: 20),

               Text(
                "Resume de votre personnalisation",
                style:TextStyle(  
                  fontSize:20,
                  fontWeight: FontWeight.bold,
                ),
               ),
               SizedBox(height: 10),

               Text("Produit : T-shirt personnalise"),
               Text("Couleur :$couleurChoisie"),
               Text("Taille : $tailleChoisie"),
               Text("Quantite : $quantite"),

               Text(
                "Prix total : ${quantite * prix} DH",
               ),
               Text(
                "Message : ${messageController.text}",
               ),
               SizedBox(height:20),
               ElevatedButton(
              onPressed: (){ 
                print("Produit ajoute au panier !");
              },
              child: Text("Ajouter au panier"),
            ),
            SizedBox(height:30),
          ],
          
        ),
      ),
    ),
      )
      )
    );
  }
}