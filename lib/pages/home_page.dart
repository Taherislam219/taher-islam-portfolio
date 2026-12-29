import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

const ink=Color(0xFFFFF8EE), panel=Color(0xFFFFFFFF), paper=Color(0xFF171923), muted=Color(0xFF66645F), gold=Color(0xFFB78632), line=Color(0xFFE8DDCB);

class HomePage extends StatefulWidget{const HomePage({super.key});@override State<HomePage> createState()=>_HomePageState();}
class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin{
 late final AnimationController _floatController=AnimationController(vsync:this,duration:const Duration(seconds:4))..repeat(reverse:true);
 @override void dispose(){_floatController.dispose();super.dispose();}
 final keys=List.generate(5,(_)=>GlobalKey());
 Map<String,dynamic>? profile; List<Map<String,dynamic>> projects=[],skills=[],journey=[]; bool loading=true;
 bool get ready=>Supabase.instance.isInitialized;
 @override void initState(){super.initState();load();}
 Future<void> load()async{
  if(!ready){setState(()=>loading=false);return;}
  try{
   final db=Supabase.instance.client;
   final r=await Future.wait([db.from('profiles').select().eq('is_published',true).limit(1),db.from('projects').select().eq('published',true).order('display_order'),db.from('skills').select().eq('published',true).order('display_order'),db.from('experiences').select().eq('published',true).order('start_date',ascending:false)]);
   if(!mounted)return;setState(() { if((r[0] as List).isNotEmpty) profile=Map<String,dynamic>.from((r[0] as List).first); projects=(r[1] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); skills=(r[2] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); journey=(r[3] as List).map((e)=>Map<String,dynamic>.from(e)).toList(); loading=false; });
  }catch(_){if(mounted)setState(()=>loading=false);}
 }
 void jump(int i){if(keys[i].currentContext!=null)Scrollable.ensureVisible(keys[i].currentContext!,duration:const Duration(milliseconds:600),curve:Curves.easeInOut);}
 Future<void> open(String? s)async{if(s==null)return;final u=Uri.tryParse(s);if(u!=null)await launchUrl(u,mode:LaunchMode.externalApplication);}
 @override Widget build(BuildContext context){
  final wide=MediaQuery.sizeOf(context).width>760;final name=profile?['full_name']??'Taher Islam Jahid';final title=profile?['professional_title']??'Software Developer  /  AI & Data Analytics Enthusiast';final bio=profile?['biography']??'I am a Computer Science & Engineering student exploring software engineering, intelligent systems and data. I enjoy turning ideas into useful, thoughtfully built digital experiences.';
  return Scaffold(body:SafeArea(child:loading?const Center(child:CircularProgressIndicator(color:gold)):CustomScrollView(slivers:[
   SliverToBoxAdapter(child:Padding(padding:EdgeInsets.symmetric(horizontal:wide?64:20,vertical:8),child:Row(children:[Text('TJ',style:GoogleFonts.cormorantGaramond(fontSize:38,color:gold,fontWeight:FontWeight.bold)),Container(width:1,height:42,color:paper.withOpacity(.8),margin:const EdgeInsets.symmetric(horizontal:14)),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Taher Islam Jahid',style:GoogleFonts.cormorantGaramond(fontSize:23,color:paper,fontWeight:FontWeight.w600)),const Text('P O R T F O L I O',style:TextStyle(color:muted,fontSize:9,letterSpacing:3))]),const Spacer(),if(wide)...['About','Work','Skills','Journey','Contact'].asMap().entries.map((e)=>TextButton(onPressed:()=>jump(e.key),child:Text(e.value.toUpperCase(),style:const TextStyle(color:muted,fontSize:10,letterSpacing:1.5)))),TextButton(onPressed:()=>open('https://github.com/Taherislam219'),child:const Text('GITHUB ↗',style:TextStyle(color:paper,fontSize:10,letterSpacing:1.4)))]))),
   SliverToBoxAdapter(child:Padding(padding:EdgeInsets.fromLTRB(wide?64:20,0,wide?64:20,wide?60:44),child:LayoutBuilder(builder:(context,constraints){
    final desktop=constraints.maxWidth>760;
    final photo=AnimatedBuilder(animation:_floatController,builder:(context,child)=>Transform.translate(offset:Offset(0,-18*_floatController.value),child:child),child:SizedBox(height:desktop?650:440,width:desktop?constraints.maxWidth*.43:math.min(constraints.maxWidth,350),child:profile?['profile_image']!=null?Image.network(profile!['profile_image'].toString(),fit:BoxFit.contain,alignment:Alignment.bottomCenter,errorBuilder:(_,__,___)=>_portraitFallback()):_portraitFallback()));
    final intro=Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
     IntrinsicWidth(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('W E L C O M E   T O   M Y   P O R T F O L I O',style:TextStyle(color:Color(0xFF5E4526),fontSize:10,letterSpacing:2.1,fontWeight:FontWeight.w600)),
      Container(width:double.infinity,height:2,color:gold,margin:const EdgeInsets.only(top:13,bottom:20)),
     ])),
     Text(name,style:GoogleFonts.cormorantGaramond(fontSize:desktop?68:48,height:.98,fontWeight:FontWeight.w600,color:paper,letterSpacing:-1.7)),
     const SizedBox(height:22),
     Text(title,style:GoogleFonts.cormorantGaramond(fontSize:desktop?27:23,height:1.15,fontWeight:FontWeight.w600,color:const Color(0xFF8C641F))),
     const SizedBox(height:20),
     ConstrainedBox(constraints:const BoxConstraints(maxWidth:470),child:Text('Building thoughtful digital experiences with modern technologies. Exploring software engineering, AI and data.',style:const TextStyle(color:muted,fontSize:14,height:1.85))),
     const SizedBox(height:28),
     Row(children:[
      _socialButton(FontAwesomeIcons.github,'GitHub','https://github.com/Taherislam219'),
      const SizedBox(width:12),
      _socialButton(FontAwesomeIcons.youtube,'YouTube','https://www.youtube.com/@taherislam3934'),
      const SizedBox(width:12),
      _socialButton(FontAwesomeIcons.linkedinIn,'LinkedIn','https://www.linkedin.com/in/taher-islam-a3aa98449/'),
     ]),
     const SizedBox(height:22),
     Wrap(spacing:12,runSpacing:12,children:[FilledButton(onPressed:()=>jump(1),style:FilledButton.styleFrom(backgroundColor:const Color(0xFF171923),foregroundColor:Colors.white,padding:const EdgeInsets.symmetric(horizontal:25,vertical:19)),child:const Text('EXPLORE MY WORK  ›',style:TextStyle(fontSize:10,letterSpacing:1.2))),OutlinedButton(onPressed:()=>jump(4),style:OutlinedButton.styleFrom(foregroundColor:paper,side:BorderSide(color:gold),padding:const EdgeInsets.symmetric(horizontal:22,vertical:19)),child:const Text('CONTACT ME',style:TextStyle(fontSize:10,letterSpacing:1.2)))]),
     const SizedBox(height:24),
     Wrap(spacing:20,runSpacing:12,children:[_meta('BASED IN','Bangladesh'),_meta('FOCUS','Software · AI · Data')])
    ]);
    return desktop?Row(crossAxisAlignment:CrossAxisAlignment.center,children:[Expanded(flex:5,child:Center(child:photo)),const SizedBox(width:56),Expanded(flex:6,child:intro)]):Column(children:[photo,const SizedBox(height:38),intro]);
   }))),
   SliverToBoxAdapter(child:Container(color:const Color(0xFFF0E2CC),padding:const EdgeInsets.symmetric(vertical:18),child:const Center(child:Text('MODERN DESIGN   /   SUPABASE POWERED   /   SECURE & RELIABLE   /   FULLY RESPONSIVE',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF76531C),fontSize:9,letterSpacing:1.4,fontWeight:FontWeight.bold))))),
   SliverToBoxAdapter(child:_section(0,'ABOUT',wide,Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('A curious mind, building\none idea at a time.',style:GoogleFonts.cormorantGaramond(fontSize:wide?60:42,height:1.05)),const SizedBox(height:25),Text(bio,style:const TextStyle(color:muted,fontSize:15,height:1.9)),const SizedBox(height:25),Wrap(spacing:50,runSpacing:18,children:[_meta('EDUCATION','BSc · Computer Science & Engineering'),_meta('UNIVERSITY','Leading University')])]))),
   SliverToBoxAdapter(child:_projectsSection(wide)),
   SliverToBoxAdapter(child:_section(2,'CAPABILITIES',wide,skills.isEmpty?_empty('Skills will appear here when published.'):Wrap(spacing:wide?48:22,runSpacing:25,children:skills.map((s)=>SizedBox(width:wide?200:MediaQuery.sizeOf(context).width/2-35,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((s['category']??'SKILL').toString().toUpperCase(),style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.5)),const SizedBox(height:8),Text(s['name']??'',style:GoogleFonts.cormorantGaramond(fontSize:27))]))).toList()))),
   SliverToBoxAdapter(child:_journeySection(wide)),
   SliverToBoxAdapter(child:_section(4,'GET IN TOUCH',wide,wide?Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Expanded(child:_ContactIntro()),const SizedBox(width:55),const Expanded(child:ContactForm())]):const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_ContactIntro(),SizedBox(height:28),ContactForm()]))),
   SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.all(24),child:Row(children:[const Text('© 2026 TAHER ISLAM JAHID',style:TextStyle(color:muted,fontSize:9,letterSpacing:1.5)),const Spacer(),const Text('BUILT WITH CURIOSITY.',style:TextStyle(color:gold,fontSize:9,letterSpacing:1.5))])))
  ])));
 }

 Widget _portraitFallback()=>Container(color:const Color(0xFFF5E9D5),alignment:Alignment.center,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.person_outline,size:100,color:gold.withOpacity(.55)),const Text('PROFILE PHOTO',style:TextStyle(color:muted,fontSize:9,letterSpacing:2))]));
 Widget _projectsSection(bool wide)=>_section(1,'SELECTED WORK',wide,
  projects.isEmpty
   ?_empty('Projects will appear here when published from the admin dashboard.')
   :GridView.builder(
    shrinkWrap:true,
    physics:const NeverScrollableScrollPhysics(),
    itemCount:projects.length,
    gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
     crossAxisCount:wide?2:1,
     crossAxisSpacing:20,
     mainAxisSpacing:20,
     mainAxisExtent:320,
    ),
    itemBuilder:(context,index){
     final project=projects[index];
     return Container(
      constraints:const BoxConstraints(minWidth:0),
      padding:const EdgeInsets.all(20),
      decoration:BoxDecoration(color:panel,border:Border.all(color:const Color(0xFFE8DDCB))),
      child:Column(
       crossAxisAlignment:CrossAxisAlignment.start,
       children:[
        Row(children:[
         Expanded(child:Text((project['category']??'PROJECT').toString().toUpperCase(),maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.7))),
         if(project['featured']==true)const Icon(Icons.star,color:gold,size:14),
        ]),
        const SizedBox(height:12),
        Text((project['title']??'').toString(),maxLines:2,overflow:TextOverflow.ellipsis,style:GoogleFonts.cormorantGaramond(fontSize:wide?32:29,height:1.05)),
        const SizedBox(height:10),
        Expanded(
         child:SingleChildScrollView(
          primary:false,
          child:Column(
           crossAxisAlignment:CrossAxisAlignment.start,
           children:[
            Text((project['description']??'').toString(),softWrap:true,style:const TextStyle(color:muted,fontSize:12,height:1.6)),
            const SizedBox(height:12),
            Wrap(spacing:6,runSpacing:6,children:((project['technologies'] as List?)??[]).map((tech)=>_tag(tech.toString())).toList()),
           ],
          ),
         ),
        ),
        const SizedBox(height:8),
        Wrap(spacing:4,runSpacing:2,children:[
         if(project['github_url']!=null)TextButton(onPressed:()=>open(project['github_url'].toString()),style:TextButton.styleFrom(minimumSize:const Size(0,36),padding:const EdgeInsets.symmetric(horizontal:8)),child:const Text('SOURCE ↗',style:TextStyle(color:gold,fontSize:10))),
         if(project['live_demo_url']!=null)TextButton(onPressed:()=>open(project['live_demo_url'].toString()),style:TextButton.styleFrom(minimumSize:const Size(0,36),padding:const EdgeInsets.symmetric(horizontal:8)),child:const Text('LIVE ↗',style:TextStyle(color:paper,fontSize:10))),
        ]),
       ],
      ),
     );
    },
   ),
 );

 Widget _journeySection(bool wide)=>_section(3,'THE JOURNEY',wide,
  journey.isEmpty
   ?_empty('Education and experience will appear here when published.')
   :Column(
    children:journey.map((entry)=>Container(
     width:double.infinity,
     padding:const EdgeInsets.symmetric(vertical:20),
     decoration:const BoxDecoration(border:Border(bottom:BorderSide(color:Color(0xFF36352F)))),
     child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,
      children:[
       Text((entry['title']??'').toString(),style:GoogleFonts.cormorantGaramond(fontSize:29)),
       Text((entry['organization']??'').toString(),style:const TextStyle(color:gold,fontSize:12)),
       const SizedBox(height:8),
       Text((entry['description']??'').toString(),style:const TextStyle(color:muted,height:1.6)),
       const SizedBox(height:8),
       Text('${entry['start_date']??''} — ${entry['end_date']??'Present'}',style:const TextStyle(color:muted,fontSize:10)),
      ],
     ),
    )).toList(),
   ),
 );
 Widget _section(int i,String title,bool wide,Widget child)=>Container(key:keys[i],padding:EdgeInsets.fromLTRB(wide?72:22,wide?82:60,wide?72:22,wide?82:60),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('0'+(i+1).toString()+' / '+title,style:const TextStyle(color:gold,fontSize:10,letterSpacing:2)),const SizedBox(height:24),child]));
 Widget _socialButton(FaIconData icon,String label,String url)=>Tooltip(message:label,child:InkWell(onTap:url.isEmpty?null:()=>open(url),borderRadius:BorderRadius.circular(30),child:Container(width:42,height:42,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:line),color:panel),alignment:Alignment.center,child:FaIcon(icon,size:17,color:url.isEmpty?muted.withOpacity(.45):paper))));
 static Widget _meta(String a,String b)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(a,style:const TextStyle(color:gold,fontSize:9,letterSpacing:1.5)),const SizedBox(height:7),Text(b,style:const TextStyle(color:muted,fontSize:11))]);
 static Widget _empty(String s)=>Container(width:double.infinity,padding:const EdgeInsets.all(24),decoration:BoxDecoration(border:Border.all(color:const Color(0xFF36352F))),child:Text(s,style:const TextStyle(color:muted,height:1.7)));
 static Widget _tag(String s)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),decoration:BoxDecoration(border:Border.all(color:const Color(0xFFE0D3BF))),child:Text(s,style:const TextStyle(color:muted,fontSize:9)));
}
class _Dot extends StatelessWidget{const _Dot();@override Widget build(BuildContext context)=>Container(width:7,height:7,decoration:const BoxDecoration(color:gold,shape:BoxShape.circle));}
class _ContactIntro extends StatelessWidget{const _ContactIntro();@override Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Have an idea?\nLet’s make it real.',style:GoogleFonts.cormorantGaramond(fontSize:52,height:1)),const SizedBox(height:18),const Text('For collaborations, opportunities or just a good conversation.',style:TextStyle(color:muted,height:1.8))]);}
class ContactForm extends StatefulWidget {
  const ContactForm({super.key});

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final subject = TextEditingController();
  final message = TextEditingController();

  String enquiryType = 'Share an idea';
  bool sendingLink = false;
  bool linkSent = false;
  bool emailVerified = false;
  bool sendingMessage = false;
  String? status;
  StreamSubscription<AuthState>? authSubscription;

  @override
  void initState() {
    super.initState();
    if (!Supabase.instance.isInitialized) return;

    final auth = Supabase.instance.client.auth;
    final currentUser = auth.currentUser;
    if (currentUser?.emailConfirmedAt != null) {
      email.text = currentUser!.email ?? '';
      emailVerified = email.text.isNotEmpty;
      if (emailVerified) {
        status = 'Your email is already verified. You can complete the form below.';
      }
    }

    authSubscription = auth.onAuthStateChange.listen((authState) {
      final user = authState.session?.user;
      final verifiedEmail = user?.email?.trim() ?? '';
      if (user != null &&
          user.emailConfirmedAt != null &&
          verifiedEmail.isNotEmpty) {
        final enteredEmail = email.text.trim();
        if (enteredEmail.isEmpty ||
            enteredEmail.toLowerCase() == verifiedEmail.toLowerCase()) {
          if (!mounted) return;
          setState(() {
            email.text = verifiedEmail;
            linkSent = false;
            emailVerified = true;
            status = 'Email verified. You can now complete and send your message.';
          });
        }
      } else if (authState.event == AuthChangeEvent.signedOut && emailVerified) {
        if (!mounted) return;
        setState(() {
          emailVerified = false;
          linkSent = false;
          status = 'Your verification session ended. Please verify your email again.';
        });
      }
    });
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    name.dispose();
    email.dispose();
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> sendVerificationLink() async {
    final address = email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) {
      setState(() => status = 'Please enter a valid email address.');
      return;
    }
    if (!Supabase.instance.isInitialized) {
      setState(() => status = 'Contact form is not configured yet.');
      return;
    }

    setState(() {
      sendingLink = true;
      status = null;
    });

    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: address,
        emailRedirectTo: Uri.base.origin,
        shouldCreateUser: true,
      );
      if (!mounted) return;
      setState(() {
        linkSent = true;
        status = 'A verification link has been sent. Open it in this browser, then return to your portfolio.';
      });
    } on AuthException catch (error) {
      if (mounted) setState(() => status = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => status = 'Could not send the verification link. Please try again shortly.');
      }
    } finally {
      if (mounted) setState(() => sendingLink = false);
    }
  }

  void checkVerification() {
    if (!Supabase.instance.isInitialized) return;
    final user = Supabase.instance.client.auth.currentUser;
    final verifiedEmail = user?.email?.trim() ?? '';
    if (user != null &&
        user.emailConfirmedAt != null &&
        verifiedEmail.isNotEmpty &&
        verifiedEmail.toLowerCase() == email.text.trim().toLowerCase()) {
      setState(() {
        emailVerified = true;
        linkSent = false;
        status = 'Email verified. You can now complete and send your message.';
      });
    } else {
      setState(() {
        status = 'We have not detected verification yet. Open the email link in this browser and try again.';
      });
    }
  }

  Future<void> submitMessage() async {
    if (!emailVerified) return;
    if (!form.currentState!.validate()) return;

    final client = Supabase.instance.client;
    final session = client.auth.currentSession;
    final verifiedEmail = session?.user.email?.trim().toLowerCase() ?? '';
    if (session == null ||
        session.user.emailConfirmedAt == null ||
        verifiedEmail != email.text.trim().toLowerCase()) {
      setState(() {
        emailVerified = false;
        linkSent = false;
        status = 'Your verification session expired. Please verify your email again.';
      });
      return;
    }

    setState(() => sendingMessage = true);
    try {
      await client.functions.invoke('contact-submit', body: {
        'sender_name': name.text.trim(),
        'sender_email': email.text.trim(),
        'subject': '[$enquiryType] \${subject.text.trim()}',
        'message': message.text.trim(),
      });
      await client.auth.signOut();
      if (!mounted) return;
      form.currentState!.reset();
      name.clear();
      email.clear();
      subject.clear();
      message.clear();
      setState(() {
        enquiryType = 'Share an idea';
        linkSent = false;
        emailVerified = false;
        status = 'Message received. Thank you — I’ll be in touch.';
      });
    } on FunctionException catch (error) {
      if (mounted) {
        setState(() {
          status = error.reasonPhrase == 'Too Many Requests'
              ? 'You have reached the message limit. Please try again later.'
              : 'Your message could not be sent. Please try again.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => status = 'Your message could not be sent. Please try again.');
      }
    } finally {
      if (mounted) setState(() => sendingMessage = false);
    }
  }

  Future<void> changeEmail() async {
    setState(() {
      linkSent = false;
      emailVerified = false;
      status = null;
    });
    if (Supabase.instance.isInitialized) {
      await Supabase.instance.client.auth.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!emailVerified) ...[
            _field(email, 'EMAIL ADDRESS', mail: true, readOnly: linkSent),
            const SizedBox(height: 17),
            FilledButton(
              onPressed: sendingLink || linkSent ? null : sendVerificationLink,
              style: FilledButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
              ),
              child: sendingLink
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'SEND VERIFICATION LINK',
                      style: TextStyle(fontSize: 10, letterSpacing: 1.2),
                    ),
            ),
            if (linkSent) ...[
              const SizedBox(height: 10),
              const Text(
                'Check your inbox and spam folder. Open the verification link in this browser.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.6),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: checkVerification,
                    child: const Text('I HAVE VERIFIED — CHECK'),
                  ),
                  TextButton(
                    onPressed: changeEmail,
                    child: const Text('CHANGE EMAIL'),
                  ),
                ],
              ),
            ],
          ],
          if (emailVerified) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2E9),
                border: Border.all(color: const Color(0xFFC9DCC8)),
              ),
              child: Text(
                '✓ EMAIL VERIFIED  ·  \${email.text.trim()}',
                style: const TextStyle(
                  color: Color(0xFF47734D),
                  fontSize: 11,
                  letterSpacing: .5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _field(name, 'YOUR NAME'),
            const SizedBox(height: 13),
            DropdownButtonFormField<String>(
              value: enquiryType,
              decoration: const InputDecoration(
                labelText: 'WHAT WOULD YOU LIKE TO DO?',
                filled: true,
                fillColor: panel,
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Share an idea', child: Text('Share an idea')),
                DropdownMenuItem(value: 'Hire me for work', child: Text('Hire me for work')),
                DropdownMenuItem(value: 'Collaboration', child: Text('Collaboration')),
              ],
              onChanged: (value) => setState(() => enquiryType = value ?? 'Share an idea'),
            ),
            const SizedBox(height: 13),
            _field(subject, 'SUBJECT'),
            const SizedBox(height: 13),
            _field(message, 'YOUR MESSAGE', lines: 5),
            const SizedBox(height: 17),
            FilledButton(
              onPressed: sendingMessage ? null : submitMessage,
              style: FilledButton.styleFrom(
                backgroundColor: paper,
                foregroundColor: ink,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
              ),
              child: sendingMessage
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'SEND MESSAGE',
                      style: TextStyle(fontSize: 10, letterSpacing: 1.3),
                    ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: changeEmail,
              child: const Text('USE A DIFFERENT EMAIL'),
            ),
          ],
          if (status != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(status!, style: const TextStyle(color: gold, fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool mail = false,
    bool readOnly = false,
    int lines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: lines,
      readOnly: readOnly,
      keyboardType: mail ? TextInputType.emailAddress : TextInputType.text,
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return 'Please complete this field';
        if (mail && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) {
          return 'Enter a valid email address';
        }
        if (lines > 1 && text.length < 10) {
          return 'Please add a little more detail';
        }
        return null;
      },
      style: const TextStyle(color: paper, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: muted, fontSize: 9, letterSpacing: 1.5),
        filled: true,
        fillColor: panel,
        border: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFE0D3BF)),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF393831)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: gold),
        ),
      ),
    );
  }
}
